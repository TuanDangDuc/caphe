package com.caphe.service;

import com.caphe.entity.MuaVu;
import com.caphe.entity.NhatKyChiPhi;
import com.caphe.entity.NongHo;
import com.caphe.exception.AuthException;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NhatKyChiPhiRepository;
import com.caphe.repository.NongHoRepository;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import jakarta.annotation.PostConstruct;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.Year;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class FarmSnapshotService {

    private static final String DEFAULT_FARMER_PLACEHOLDER = "Chủ nông hộ";
    private static final String LEGACY_FARMER_NAME = "Hà Hoa";
    private static final String DEFAULT_GARDEN_PLACEHOLDER = "Khu vườn của tôi";
    private static final String LEGACY_GARDEN_NAME = "Vườn Minh Hòa";
    private static final Pattern EXPENSE_META_PATTERN =
            Pattern.compile("\\s*\\[SL:([^|\\]]+)\\|([^|\\]]*)\\|([^\\]]+)\\]$");

    private static final int MAX_SNAPSHOT_CHARS = 512_000;
    private static final int MAX_SEASONS = 50;
    private static final int MAX_EXPENSES = 500;
    private static final int MAX_HARVESTS = 500;
    private static final int MAX_SHORT_TEXT = 200;
    private static final int MAX_NOTE_TEXT = 2000;

    private final NongHoRepository nongHoRepository;
    private final MuaVuRepository muaVuRepository;
    private final NhatKyChiPhiRepository nhatKyChiPhiRepository;
    private final JdbcTemplate jdbcTemplate;
    private final ObjectMapper objectMapper = new ObjectMapper().findAndRegisterModules();

    @PostConstruct
    public void dropLegacySnapshotTable() {
        try {
            jdbcTemplate.execute("DROP TABLE IF EXISTS farm_snapshot");
        } catch (Exception ignored) {
            // Ignore when schema does not support or lacks the table.
        }
    }

    @Transactional(readOnly = true)
    public Optional<String> getSnapshot(String farmId) {
        Optional<UUID> nongHoIdOpt = parseUuid(farmId);
        if (nongHoIdOpt.isEmpty()) {
            return Optional.empty();
        }
        Optional<NongHo> nongHoOpt = nongHoRepository.findById(nongHoIdOpt.get());
        if (nongHoOpt.isEmpty()) {
            return Optional.empty();
        }
        NongHo nongHo = nongHoOpt.get();
        List<MuaVu> seasons = muaVuRepository.findByNongHoId(nongHo.getId()).stream()
                .sorted(Comparator.comparing(
                        (MuaVu m) -> m.getNamCanhTac() != null ? m.getNamCanhTac() : 0)
                        .reversed())
                .toList();
        List<NhatKyChiPhi> expenses = nhatKyChiPhiRepository.findByMuaVuNongHoId(nongHo.getId()).stream()
                .sorted(Comparator.comparing(
                        (NhatKyChiPhi e) -> e.getNgayGhiNhan() != null ? e.getNgayGhiNhan() : LocalDate.MIN)
                        .reversed())
                .toList();

        boolean hasCustomName = isNonBlank(nongHo.getHoTen());
        boolean hasCustomRegion = isNonBlank(nongHo.getKhuVuc());
        if (seasons.isEmpty() && expenses.isEmpty() && !hasCustomName && !hasCustomRegion) {
            return Optional.empty();
        }

        String farmerDisplay = hasCustomName
                ? nongHo.getHoTen().trim()
                : (isNonBlank(nongHo.getSoDienThoai())
                        ? nongHo.getSoDienThoai().trim()
                        : (isNonBlank(nongHo.getEmail()) ? nongHo.getEmail().trim() : DEFAULT_FARMER_PLACEHOLDER));
        String gardenDisplay = hasCustomRegion ? nongHo.getKhuVuc().trim() : DEFAULT_GARDEN_PLACEHOLDER;

        String activeSeasonId = seasons.stream()
                .filter(s -> !"Đã khép".equals(s.getTrangThai()))
                .map(s -> s.getId().toString())
                .findFirst()
                .orElse(seasons.isEmpty() ? "" : seasons.get(0).getId().toString());

        Map<UUID, BigDecimal> expenseSumBySeason = new HashMap<>();
        for (NhatKyChiPhi nk : expenses) {
            if (nk.getMuaVu() != null && nk.getSoTien() != null) {
                expenseSumBySeason.merge(nk.getMuaVu().getId(), nk.getSoTien(), BigDecimal::add);
            }
        }

        ObjectNode root = objectMapper.createObjectNode();
        root.put("farmer", farmerDisplay);
        root.put("garden", gardenDisplay);
        root.put("seasonId", activeSeasonId);
        root.put("currentStage", 0);
        root.put("phoiSayConfirmed", false);

        ArrayNode seasonsNode = root.putArray("seasons");
        ArrayNode harvestsNode = root.putArray("harvests");
        for (MuaVu mv : seasons) {
            int nam = mv.getNamCanhTac() != null ? mv.getNamCanhTac() : Year.now().getValue();
            String seasonTen = isNonBlank(mv.getTenMuaVu()) ? mv.getTenMuaVu() : ("Vụ " + nam + "–" + (nam + 1));
            ObjectNode s = objectMapper.createObjectNode();
            s.put("id", mv.getId().toString());
            s.put("ten", seasonTen);
            s.put("nam", nam);
            s.put("batDau", LocalDate.of(nam, 7, 25).atStartOfDay().toString());
            s.put("ketThuc", LocalDate.of(nam + 1, 7, 24).atStartOfDay().toString());
            s.put("khuVuon", gardenDisplay);
            s.put("dienTichHa", 1.0);
            s.put("trangThai", isNonBlank(mv.getTrangThai()) ? mv.getTrangThai() : "Đang canh tác");
            s.put("mucTieuTuoiKg", mv.getTongCaTuoiKg() != null ? mv.getTongCaTuoiKg().doubleValue() : 0.0);
            seasonsNode.add(s);

            if (mv.getTongCaNhanKg() != null && mv.getTongCaNhanKg().compareTo(BigDecimal.ZERO) > 0) {
                BigDecimal freshKg = mv.getTongCaTuoiKg() != null ? mv.getTongCaTuoiKg() : BigDecimal.ZERO;
                BigDecimal expSum = expenseSumBySeason.getOrDefault(mv.getId(), BigDecimal.ZERO);
                BigDecimal netProfit = mv.getLoiNhuanRong() != null ? mv.getLoiNhuanRong() : BigDecimal.ZERO;
                BigDecimal revenue = netProfit.add(expSum);
                if (revenue.compareTo(BigDecimal.ZERO) < 0) {
                    revenue = BigDecimal.ZERO;
                }
                double freshVal = freshKg.doubleValue();
                double donGia = freshVal > 0 ? revenue.doubleValue() / freshVal : 0.0;

                ObjectNode h = objectMapper.createObjectNode();
                h.put("id", "th-" + mv.getId());
                h.put("vuId", mv.getId().toString());
                h.put("khuVuon", gardenDisplay);
                h.put("ngay", LocalDate.of(nam, 11, 15).atStartOfDay().toString());
                h.put("khoiLuongTuoiKg", freshVal);
                h.put("donGia", donGia);
                h.put("khoiLuongNhanKg", mv.getTongCaNhanKg().doubleValue());
                h.put("loai", "Hái chọn");
                h.put("doAm", 24.0);
                h.put("ghiChu", "Tổng hợp " + seasonTen);
                h.put("daPhoi", true);
                harvestsNode.add(h);
            }
        }

        ArrayNode expensesNode = root.putArray("expenses");
        for (NhatKyChiPhi nk : expenses) {
            String rawNote = nk.getGhiChu() != null ? nk.getGhiChu() : "";
            double soLuong = 1.0;
            String donVi = "lần";
            double donGia = nk.getSoTien() != null ? nk.getSoTien().doubleValue() : 0.0;
            String cleanNote = rawNote;

            Matcher matcher = EXPENSE_META_PATTERN.matcher(rawNote);
            if (matcher.find()) {
                double parsedQty = parseDoubleOr(matcher.group(1), soLuong);
                String parsedUnit = matcher.group(2).trim();
                double parsedPrice = parseDoubleOr(matcher.group(3), donGia);
                if (parsedQty > 0) {
                    soLuong = parsedQty;
                }
                if (!parsedUnit.isEmpty()) {
                    donVi = parsedUnit;
                }
                if (parsedPrice >= 0) {
                    donGia = parsedPrice;
                }
                cleanNote = matcher.replaceFirst("").trim();
            }

            ObjectNode e = objectMapper.createObjectNode();
            e.put("id", nk.getId().toString());
            e.put("vuId", nk.getMuaVu() != null ? nk.getMuaVu().getId().toString() : activeSeasonId);
            e.put("khuVuon", gardenDisplay);
            e.put("loai", isNonBlank(nk.getHangMucChiPhi()) ? nk.getHangMucChiPhi() : "Vật tư khác");
            e.put("giaiDoan", isNonBlank(nk.getGiaiDoanSinhTruong()) ? nk.getGiaiDoanSinhTruong() : "Tưới nước");
            LocalDate ngay = nk.getNgayGhiNhan() != null ? nk.getNgayGhiNhan() : LocalDate.now();
            e.put("ngay", ngay.atStartOfDay().toString());
            e.put("soLuong", soLuong);
            e.put("donGia", donGia);
            e.put("donVi", donVi);
            e.put("ghiChu", cleanNote);
            expensesNode.add(e);
        }

        root.putArray("prices");

        try {
            return Optional.of(objectMapper.writeValueAsString(root));
        } catch (Exception e) {
            throw new IllegalStateException("Không thể tạo JSON đồng bộ nông hộ", e);
        }
    }

    @Transactional
    public void saveSnapshot(String farmId, String snapshotJson) {
        if (snapshotJson == null || snapshotJson.length() > MAX_SNAPSHOT_CHARS) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Dữ liệu đồng bộ vượt quá giới hạn cho phép");
        }
        UUID nongHoId = parseUuid(farmId)
                .orElseThrow(() -> new AuthException(HttpStatus.BAD_REQUEST, "Mã nông hộ không hợp lệ"));
        NongHo nongHo = nongHoRepository.findById(nongHoId)
                .orElseThrow(() -> new ResourceNotFoundException("NongHo", nongHoId));

        JsonNode root;
        try {
            root = objectMapper.readTree(snapshotJson);
        } catch (Exception e) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Dữ liệu đồng bộ không hợp lệ");
        }
        if (root == null || !root.isObject()) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Dữ liệu đồng bộ không hợp lệ");
        }

        String rawFarmer = textOrNull(root, "farmer");
        if (isNonBlank(rawFarmer)) {
            String cleanFarmer = truncate(rawFarmer.trim(), MAX_SHORT_TEXT);
            if (!isPlaceholderFarmer(cleanFarmer, nongHo)) {
                nongHo.setHoTen(cleanFarmer);
            }
        }
        String rawGarden = textOrNull(root, "garden");
        if (isNonBlank(rawGarden)) {
            String cleanGarden = truncate(rawGarden.trim(), MAX_SHORT_TEXT);
            if (!isPlaceholderGarden(cleanGarden)) {
                nongHo.setKhuVuc(cleanGarden);
            }
        }
        nongHoRepository.save(nongHo);

        List<MuaVu> existingSeasons = muaVuRepository.findByNongHoId(nongHoId);
        Map<String, MuaVu> seasonByClientId = new HashMap<>();
        Map<UUID, MuaVu> uniqueSeasonsById = new LinkedHashMap<>();
        Set<UUID> matchedSeasonIds = new HashSet<>();

        JsonNode seasonsNode = root.get("seasons");
        if (seasonsNode != null && seasonsNode.isArray()) {
            int count = 0;
            for (JsonNode sNode : seasonsNode) {
                if (++count > MAX_SEASONS) break;
                String rawSeasonId = textOrNull(sNode, "id");
                String ten = truncate(textOrElse(sNode, "ten", textOrElse(sNode, "name", "Vụ mùa")), MAX_SHORT_TEXT);
                int nam = intOrElse(sNode, "nam", intOrElse(sNode, "year", Year.now().getValue()));
                String trangThai = truncate(textOrElse(sNode, "trangThai", "Đang canh tác"), MAX_SHORT_TEXT);
                BigDecimal mucTieuTuoiKg = decimalOrElse(sNode, "mucTieuTuoiKg", BigDecimal.ZERO).max(BigDecimal.ZERO);

                MuaVu entity = findMatchingSeason(existingSeasons, matchedSeasonIds, rawSeasonId, ten, nam);
                if (entity == null) {
                    entity = MuaVu.builder().nongHo(nongHo).build();
                }
                entity.setNongHo(nongHo);
                entity.setTenMuaVu(ten);
                entity.setNamCanhTac(nam);
                entity.setTrangThai(trangThai);
                entity.setTongCaTuoiKg(mucTieuTuoiKg);
                MuaVu saved = muaVuRepository.save(entity);
                matchedSeasonIds.add(saved.getId());
                uniqueSeasonsById.put(saved.getId(), saved);
                if (isNonBlank(rawSeasonId)) {
                    seasonByClientId.put(rawSeasonId, saved);
                }
                seasonByClientId.put(saved.getId().toString(), saved);
            }
        }

        MuaVu fallbackSeason = uniqueSeasonsById.values().stream()
                .findFirst()
                .orElseGet(() -> existingSeasons.isEmpty() ? null : existingSeasons.get(0));

        Map<UUID, BigDecimal> expenseTotalBySeason = new HashMap<>();
        List<NhatKyChiPhi> existingExpenses = nhatKyChiPhiRepository.findByMuaVuNongHoId(nongHoId);

        JsonNode expensesNode = root.get("expenses");
        if (expensesNode != null && expensesNode.isArray()) {
            Map<UUID, NhatKyChiPhi> existingById = new HashMap<>();
            for (NhatKyChiPhi nk : existingExpenses) {
                existingById.put(nk.getId(), nk);
            }

            Set<UUID> retainedExpenseIds = new HashSet<>();
            int expCount = 0;
            for (JsonNode eNode : expensesNode) {
                if (++expCount > MAX_EXPENSES) break;
                if (fallbackSeason == null) {
                    int year = Year.now().getValue();
                    fallbackSeason = muaVuRepository.save(MuaVu.builder()
                            .nongHo(nongHo)
                            .tenMuaVu("Vụ " + year + "–" + (year + 1))
                            .namCanhTac(year)
                            .trangThai("Đang canh tác")
                            .tongCaTuoiKg(BigDecimal.ZERO)
                            .build());
                    uniqueSeasonsById.put(fallbackSeason.getId(), fallbackSeason);
                }

                String vuId = textOrNull(eNode, "vuId");
                MuaVu targetSeason = isNonBlank(vuId)
                        ? seasonByClientId.getOrDefault(vuId, fallbackSeason)
                        : fallbackSeason;

                String rawExpId = textOrNull(eNode, "id");
                Optional<UUID> expUuid = parseUuid(rawExpId);
                NhatKyChiPhi entity = expUuid
                        .map(existingById::get)
                        .orElseGet(NhatKyChiPhi::new);

                String loai = truncate(
                        textOrElse(eNode, "loai", textOrElse(eNode, "hangMucChiPhi", textOrElse(eNode, "title", "Vật tư khác"))),
                        MAX_SHORT_TEXT);
                String giaiDoan = truncate(
                        textOrElse(eNode, "giaiDoan", textOrElse(eNode, "giaiDoanSinhTruong", "Tưới nước")),
                        MAX_SHORT_TEXT);
                LocalDate ngay = parseDateOrElse(
                        textOrNull(eNode, "ngay"),
                        parseDateOrElse(textOrNull(eNode, "ngayGhiNhan"), LocalDate.now()));

                BigDecimal soLuong = decimalOrNull(eNode, "soLuong");
                BigDecimal donGia = decimalOrNull(eNode, "donGia");
                String donVi = truncate(textOrElse(eNode, "donVi", "kg"), 50).replace("|", "/");

                BigDecimal soTien;
                if (soLuong != null && donGia != null
                        && soLuong.compareTo(BigDecimal.ZERO) > 0
                        && donGia.compareTo(BigDecimal.ZERO) >= 0) {
                    soTien = soLuong.multiply(donGia);
                } else {
                    soTien = decimalOrElse(eNode, "soTien", decimalOrElse(eNode, "amount", BigDecimal.ZERO))
                            .max(BigDecimal.ZERO);
                }

                String rawNote = textOrElse(eNode, "ghiChu", "");
                String cleanNote = EXPENSE_META_PATTERN.matcher(rawNote).replaceFirst("").trim();
                String storedNote;
                if (soLuong != null && donGia != null) {
                    String meta = "[SL:" + soLuong.stripTrailingZeros().toPlainString()
                            + "|" + donVi
                            + "|" + donGia.stripTrailingZeros().toPlainString() + "]";
                    int maxClean = Math.max(0, MAX_NOTE_TEXT - meta.length() - 1);
                    String trimmedClean = truncate(cleanNote, maxClean);
                    storedNote = trimmedClean.isEmpty() ? meta : (trimmedClean + " " + meta);
                } else {
                    storedNote = truncate(cleanNote, MAX_NOTE_TEXT);
                }

                entity.setMuaVu(targetSeason);
                entity.setHangMucChiPhi(loai);
                entity.setGiaiDoanSinhTruong(giaiDoan);
                entity.setNgayGhiNhan(ngay);
                entity.setSoTien(soTien);
                entity.setGhiChu(storedNote);

                NhatKyChiPhi saved = nhatKyChiPhiRepository.save(entity);
                retainedExpenseIds.add(saved.getId());
                expenseTotalBySeason.merge(targetSeason.getId(), soTien, BigDecimal::add);
            }

            for (NhatKyChiPhi existing : existingExpenses) {
                if (!retainedExpenseIds.contains(existing.getId())) {
                    nhatKyChiPhiRepository.delete(existing);
                }
            }
        } else {
            for (NhatKyChiPhi nk : existingExpenses) {
                if (nk.getMuaVu() != null && nk.getSoTien() != null) {
                    expenseTotalBySeason.merge(nk.getMuaVu().getId(), nk.getSoTien(), BigDecimal::add);
                }
            }
        }

        JsonNode harvestsNode = root.get("harvests");
        if (harvestsNode != null && harvestsNode.isArray()) {
            Map<UUID, BigDecimal> freshBySeason = new HashMap<>();
            Map<UUID, BigDecimal> greenBySeason = new HashMap<>();
            Map<UUID, BigDecimal> revBySeason = new HashMap<>();

            int hCount = 0;
            for (JsonNode hNode : harvestsNode) {
                if (++hCount > MAX_HARVESTS) break;
                String vuId = textOrNull(hNode, "vuId");
                MuaVu targetSeason = isNonBlank(vuId)
                        ? seasonByClientId.getOrDefault(vuId, fallbackSeason)
                        : fallbackSeason;
                if (targetSeason == null) continue;

                BigDecimal fresh = decimalOrElse(hNode, "khoiLuongTuoiKg", BigDecimal.ZERO).max(BigDecimal.ZERO);
                BigDecimal green = decimalOrElse(hNode, "khoiLuongNhanKg", BigDecimal.ZERO).max(BigDecimal.ZERO);
                BigDecimal donGia = decimalOrElse(hNode, "donGia", BigDecimal.ZERO).max(BigDecimal.ZERO);
                BigDecimal rev = fresh.multiply(donGia);

                freshBySeason.merge(targetSeason.getId(), fresh, BigDecimal::add);
                greenBySeason.merge(targetSeason.getId(), green, BigDecimal::add);
                revBySeason.merge(targetSeason.getId(), rev, BigDecimal::add);
            }

            for (MuaVu mv : uniqueSeasonsById.values()) {
                UUID sid = mv.getId();
                BigDecimal freshSum = freshBySeason.getOrDefault(sid, BigDecimal.ZERO);
                BigDecimal greenSum = greenBySeason.getOrDefault(sid, BigDecimal.ZERO);
                BigDecimal revSum = revBySeason.getOrDefault(sid, BigDecimal.ZERO);
                BigDecimal expSum = expenseTotalBySeason.getOrDefault(sid, BigDecimal.ZERO);

                if (freshSum.compareTo(BigDecimal.ZERO) > 0 || greenSum.compareTo(BigDecimal.ZERO) > 0) {
                    if (freshSum.compareTo(BigDecimal.ZERO) > 0) {
                        mv.setTongCaTuoiKg(freshSum);
                    }
                    mv.setTongCaNhanKg(greenSum);
                    mv.setTyLeHaoHut(
                            greenSum.compareTo(BigDecimal.ZERO) > 0
                                    ? freshSum.divide(greenSum, 2, RoundingMode.HALF_UP)
                                    : BigDecimal.ZERO);
                    mv.setGiaVonHoaVon(
                            greenSum.compareTo(BigDecimal.ZERO) > 0
                                    ? expSum.divide(greenSum, 2, RoundingMode.HALF_UP)
                                    : BigDecimal.ZERO);
                    mv.setLoiNhuanRong(revSum.subtract(expSum));
                } else {
                    mv.setTongCaNhanKg(BigDecimal.ZERO);
                    mv.setTyLeHaoHut(BigDecimal.ZERO);
                    mv.setGiaVonHoaVon(BigDecimal.ZERO);
                    mv.setLoiNhuanRong(BigDecimal.ZERO);
                }
                muaVuRepository.save(mv);
            }
        }
    }

    private MuaVu findMatchingSeason(
            List<MuaVu> existingSeasons,
            Set<UUID> matchedSeasonIds,
            String rawSeasonId,
            String ten,
            int nam) {
        Optional<UUID> parsedId = parseUuid(rawSeasonId);
        if (parsedId.isPresent()) {
            for (MuaVu mv : existingSeasons) {
                if (!matchedSeasonIds.contains(mv.getId()) && mv.getId().equals(parsedId.get())) {
                    return mv;
                }
            }
        }
        for (MuaVu mv : existingSeasons) {
            if (!matchedSeasonIds.contains(mv.getId())
                    && Objects.equals(mv.getNamCanhTac(), nam)
                    && Objects.equals(mv.getTenMuaVu(), ten)) {
                return mv;
            }
        }
        return null;
    }

    private String truncate(String value, int maxLength) {
        if (value == null || value.length() <= maxLength) {
            return value;
        }
        return value.substring(0, maxLength);
    }

    private boolean isPlaceholderFarmer(String value, NongHo nongHo) {
        return value.equals(DEFAULT_FARMER_PLACEHOLDER)
                || value.equals(LEGACY_FARMER_NAME)
                || (isNonBlank(nongHo.getSoDienThoai()) && value.equals(nongHo.getSoDienThoai().trim()))
                || (isNonBlank(nongHo.getEmail()) && value.equalsIgnoreCase(nongHo.getEmail().trim()));
    }

    private boolean isPlaceholderGarden(String value) {
        return value.equals(DEFAULT_GARDEN_PLACEHOLDER) || value.equals(LEGACY_GARDEN_NAME);
    }

    private Optional<UUID> parseUuid(String raw) {
        if (!isNonBlank(raw)) return Optional.empty();
        try {
            return Optional.of(UUID.fromString(raw.trim()));
        } catch (IllegalArgumentException e) {
            return Optional.empty();
        }
    }

    private boolean isNonBlank(String value) {
        return value != null && !value.isBlank();
    }

    private String textOrNull(JsonNode node, String field) {
        if (node == null || !node.has(field) || node.get(field).isNull()) return null;
        String text = node.get(field).asText();
        return text == null ? null : text;
    }

    private String textOrElse(JsonNode node, String field, String fallback) {
        String text = textOrNull(node, field);
        return isNonBlank(text) ? text : fallback;
    }

    private int intOrElse(JsonNode node, String field, int fallback) {
        if (node == null || !node.has(field) || node.get(field).isNull()) return fallback;
        JsonNode val = node.get(field);
        if (val.isNumber()) return val.asInt();
        try {
            return Integer.parseInt(val.asText().trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    private BigDecimal decimalOrNull(JsonNode node, String field) {
        if (node == null || !node.has(field) || node.get(field).isNull()) return null;
        JsonNode val = node.get(field);
        if (val.isNumber()) return val.decimalValue();
        try {
            return new BigDecimal(val.asText().trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private BigDecimal decimalOrElse(JsonNode node, String field, BigDecimal fallback) {
        BigDecimal parsed = decimalOrNull(node, field);
        return parsed != null ? parsed : fallback;
    }

    private double parseDoubleOr(String raw, double fallback) {
        try {
            return Double.parseDouble(raw.trim());
        } catch (Exception e) {
            return fallback;
        }
    }

    private LocalDate parseDateOrElse(String raw, LocalDate fallback) {
        if (!isNonBlank(raw)) return fallback;
        String trimmed = raw.trim();
        try {
            if (trimmed.length() >= 10) {
                return LocalDate.parse(trimmed.substring(0, 10));
            }
            return LocalDate.parse(trimmed);
        } catch (Exception e) {
            return fallback;
        }
    }
}
