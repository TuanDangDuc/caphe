package com.caphe.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

/** Fetches and caches coffee market prices and daily history from api.chocaphe.vn. */
@Service
public class CoffeePriceService {
    private static final String BASE_URL = "https://api.chocaphe.vn/v1/prices";
    private static final ZoneId VN_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final Duration TODAY_TTL = Duration.ofMinutes(10);

    private final RestClient restClient;
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final Map<LocalDate, CachedSnapshot> dailyCache = new ConcurrentHashMap<>();
    private volatile CachedSnapshot latestSnapshot;

    public CoffeePriceService(RestClient.Builder restClientBuilder) {
        this.restClient = restClientBuilder.build();
    }

    public Map<String, Object> getSources() {
        JsonNode root = fetchLatest();
        if (root == null) {
            return Map.of("sources", List.of());
        }
        JsonNode data = root.path("data");
        String updatedAt = resolveIsoTimestamp(data);
        double usdVnd = extractUsdVnd(data.path("domestic_price").path("item"));
        String aiNote = data.path("ai_analysis").asText("").trim();

        List<Map<String, Object>> sources = new ArrayList<>();
        Map<String, Object> domestic = buildDomesticSource(data, updatedAt, usdVnd, aiNote);
        if (domestic != null) {
            sources.add(domestic);
        }
        Map<String, Object> robusta = buildIntlSource(
            data.path("international_price").path("coffee_liffe"),
            "ice-robusta",
            "Sàn ICE Robusta London",
            "London",
            false,
            usdVnd,
            updatedAt
        );
        if (robusta != null) {
            sources.add(robusta);
        }
        Map<String, Object> arabica = buildIntlSource(
            data.path("international_price").path("coffee_ice"),
            "ice-arabica",
            "Sàn ICE Arabica New York",
            "New York",
            true,
            usdVnd,
            updatedAt
        );
        if (arabica != null) {
            sources.add(arabica);
        }
        return Map.of("sources", sources);
    }

    public List<Map<String, Object>> getHistory(String sourceId, int days) {
        int safeDays = Math.max(2, Math.min(days, 30));
        LocalDate today = LocalDate.now(VN_ZONE);
        List<Map<String, Object>> points = new ArrayList<>();
        for (int i = safeDays - 1; i >= 0; i--) {
            LocalDate date = today.minusDays(i);
            JsonNode root = i == 0 ? fetchLatest() : fetchByDate(date);
            if (root == null) {
                continue;
            }
            double price = extractSeriesPrice(root.path("data"), sourceId);
            if (price > 0) {
                Map<String, Object> point = new LinkedHashMap<>();
                point.put("date", date.toString());
                point.put("price", price);
                points.add(point);
            }
        }
        return points;
    }

    private JsonNode fetchLatest() {
        CachedSnapshot current = latestSnapshot;
        if (current != null && Duration.between(current.fetchedAt, Instant.now()).compareTo(TODAY_TTL) < 0) {
            return current.payload;
        }
        JsonNode root = callApi(BASE_URL);
        if (root != null) {
            latestSnapshot = new CachedSnapshot(root, Instant.now());
            LocalDate apiDate = parseDate(root.path("data").path("date").asText(""));
            if (apiDate != null) {
                dailyCache.put(apiDate, latestSnapshot);
            }
            return root;
        }
        return current != null ? current.payload : null;
    }

    private JsonNode fetchByDate(LocalDate date) {
        CachedSnapshot cached = dailyCache.get(date);
        if (cached != null) {
            return cached.payload;
        }
        JsonNode root = callApi(BASE_URL + "?date=" + date);
        if (root != null) {
            dailyCache.put(date, new CachedSnapshot(root, Instant.now()));
        }
        return root;
    }

    private JsonNode callApi(String url) {
        try {
            String body = restClient.get().uri(url).retrieve().body(String.class);
            if (body == null || body.isBlank()) {
                return null;
            }
            JsonNode root = objectMapper.readTree(body);
            if (root.path("status_code").asInt(200) != 200 || root.path("data").isMissingNode()) {
                return null;
            }
            return root;
        } catch (RuntimeException | java.io.IOException ignored) {
            return null;
        }
    }

    private Map<String, Object> buildDomesticSource(JsonNode data, String updatedAt, double usdVnd, String aiNote) {
        JsonNode domestic = data.path("domestic_price");
        JsonNode items = domestic.path("item");
        List<Map<String, Object>> quotes = new ArrayList<>();
        if (items.isArray()) {
            for (JsonNode item : items) {
                String market = item.path("market").asText("").trim();
                if (market.isEmpty() || market.contains("Tỷ giá") || market.contains("Hồ tiêu")) {
                    continue;
                }
                double price = parseNumber(item.path("average_price").asText(""));
                if (price <= 0) {
                    continue;
                }
                double changeAmount = parseSignedNumber(item.path("price_change").asText(""));
                double ref = price - changeAmount > 0 ? price - changeAmount : price;
                double pct = ref > 0 ? (changeAmount / ref) * 100.0 : 0.0;

                Map<String, Object> quote = new LinkedHashMap<>();
                quote.put("sourceId", "bmt-farmgate");
                quote.put("source", "api.chocaphe.vn");
                quote.put("region", market);
                quote.put("price", price);
                quote.put("changePercent", pct);
                quote.put("referencePrice", ref);
                quote.put("changeAmount", changeAmount);
                quote.put("buyPrice", price);
                quote.put("sellPrice", price);
                quote.put("updatedAt", updatedAt);
                quote.put("note", buildDomesticNote(usdVnd, aiNote));
                quotes.add(quote);
            }
        }
        if (quotes.isEmpty()) {
            double avgPrice = parseNumber(domestic.path("average_price").asText(""));
            if (avgPrice <= 0) {
                return null;
            }
            double changeAmount = parseSignedNumber(domestic.path("price_change").asText(""));
            double ref = avgPrice - changeAmount > 0 ? avgPrice - changeAmount : avgPrice;
            double pct = ref > 0 ? (changeAmount / ref) * 100.0 : 0.0;
            Map<String, Object> quote = new LinkedHashMap<>();
            quote.put("sourceId", "bmt-farmgate");
            quote.put("source", "api.chocaphe.vn");
            quote.put("region", "Tây Nguyên");
            quote.put("price", avgPrice);
            quote.put("changePercent", pct);
            quote.put("referencePrice", ref);
            quote.put("changeAmount", changeAmount);
            quote.put("updatedAt", updatedAt);
            quote.put("note", buildDomesticNote(usdVnd, aiNote));
            quotes.add(quote);
        }

        Map<String, Object> source = new LinkedHashMap<>();
        source.put("id", "bmt-farmgate");
        source.put("name", "Cà phê Tây Nguyên (Nội địa)");
        source.put("description", aiNote.isEmpty() ? "Giá cà phê nhân xô các tỉnh Tây Nguyên" : aiNote);
        source.put("updatedAt", updatedAt);
        source.put("quotes", quotes);
        return source;
    }

    private String buildDomesticNote(double usdVnd, String aiNote) {
        String fx = "Tỷ giá: " + Math.round(usdVnd) + " đ/USD.";
        return aiNote.isEmpty() ? fx : aiNote + " · " + fx;
    }

    private Map<String, Object> buildIntlSource(
            JsonNode rows,
            String id,
            String name,
            String region,
            boolean isCentsPerLb,
            double usdVnd,
            String updatedAt) {
        if (!rows.isArray() || rows.isEmpty()) {
            return null;
        }
        JsonNode front = rows.get(0);
        double ask = parseNumber(front.path("Ask").asText(""));
        if (ask <= 0) {
            return null;
        }
        double vndPerKg = convertIntlToVndPerKg(ask, isCentsPerLb, usdVnd);
        double pct = parseSignedNumber(front.path("PtcChange").asText(""));
        double prevAsk = parseNumber(front.path("Previous").asText(""));
        double refVnd = prevAsk > 0 ? convertIntlToVndPerKg(prevAsk, isCentsPerLb, usdVnd) : vndPerKg;
        String contract = front.path("Month").asText("");
        String unit = isCentsPerLb ? "cent/lb" : "USD/tấn";

        Map<String, Object> quote = new LinkedHashMap<>();
        quote.put("sourceId", id);
        quote.put("source", "api.chocaphe.vn");
        quote.put("region", region);
        quote.put("price", vndPerKg);
        quote.put("changePercent", pct);
        quote.put("referencePrice", refVnd);
        quote.put("changeAmount", vndPerKg - refVnd);
        quote.put("updatedAt", updatedAt);
        quote.put(
            "note",
            String.format(
                "Kỳ hạn %s: %.2f %s (Mở %s · Cao %s · Thấp %s). Tỷ giá %d đ/USD.",
                contract,
                ask,
                unit,
                front.path("Open").asText("-"),
                front.path("High").asText("-"),
                front.path("Low").asText("-"),
                Math.round(usdVnd)
            )
        );

        Map<String, Object> source = new LinkedHashMap<>();
        source.put("id", id);
        source.put("name", name);
        source.put("description", "Giá kỳ hạn " + region + " (" + contract + ")");
        source.put("updatedAt", updatedAt);
        source.put("quotes", List.of(quote));
        return source;
    }

    private double extractSeriesPrice(JsonNode data, String sourceId) {
        double usdVnd = extractUsdVnd(data.path("domestic_price").path("item"));
        if ("ice-robusta".equals(sourceId)) {
            JsonNode rows = data.path("international_price").path("coffee_liffe");
            if (rows.isArray() && !rows.isEmpty()) {
                return convertIntlToVndPerKg(parseNumber(rows.get(0).path("Ask").asText("")), false, usdVnd);
            }
            return 0;
        }
        if ("ice-arabica".equals(sourceId)) {
            JsonNode rows = data.path("international_price").path("coffee_ice");
            if (rows.isArray() && !rows.isEmpty()) {
                return convertIntlToVndPerKg(parseNumber(rows.get(0).path("Ask").asText("")), true, usdVnd);
            }
            return 0;
        }
        JsonNode items = data.path("domestic_price").path("item");
        if (items.isArray()) {
            for (JsonNode item : items) {
                if ("Đắk Lắk".equalsIgnoreCase(item.path("market").asText("").trim())) {
                    double p = parseNumber(item.path("average_price").asText(""));
                    if (p > 0) return p;
                }
            }
        }
        return parseNumber(data.path("domestic_price").path("average_price").asText(""));
    }

    private double extractUsdVnd(JsonNode items) {
        if (items.isArray()) {
            for (JsonNode item : items) {
                if (item.path("market").asText("").contains("Tỷ giá")) {
                    double val = parseNumber(item.path("average_price").asText(""));
                    if (val > 0) return val;
                }
            }
        }
        return 25660.0;
    }

    private double convertIntlToVndPerKg(double ask, boolean isCentsPerLb, double usdVnd) {
        if (ask <= 0) return 0;
        if (isCentsPerLb) {
            double usdPerLb = ask > 20 ? ask / 100.0 : ask;
            return Math.round(usdPerLb * 2.20462 * usdVnd);
        }
        return Math.round(ask * usdVnd / 1000.0);
    }

    private double parseNumber(String raw) {
        String cleaned = raw.replaceAll("[^0-9.]", "");
        if (cleaned.isEmpty()) return 0;
        try {
            return Double.parseDouble(cleaned);
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private double parseSignedNumber(String raw) {
        String cleaned = raw.replaceAll("[^0-9.+-]", "");
        if (cleaned.isEmpty() || "+".equals(cleaned) || "-".equals(cleaned)) return 0;
        try {
            return Double.parseDouble(cleaned);
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private String resolveIsoTimestamp(JsonNode data) {
        LocalDate date = parseDate(data.path("date").asText(""));
        LocalDate resolved = date != null ? date : LocalDate.now(VN_ZONE);
        return resolved.atTime(12, 0).atZone(VN_ZONE).toOffsetDateTime().toString();
    }

    private LocalDate parseDate(String raw) {
        try {
            return raw == null || raw.isBlank() ? null : LocalDate.parse(raw.trim());
        } catch (Exception ignored) {
            return null;
        }
    }

    private record CachedSnapshot(JsonNode payload, Instant fetchedAt) {}
}
