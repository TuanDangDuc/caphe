package com.caphe.service.impl;

import com.caphe.dto.PhieuChotGiaRequest;
import com.caphe.dto.PhieuChotGiaResponse;
import com.caphe.entity.KhoanUngTruoc;
import com.caphe.entity.MuaVu;
import com.caphe.entity.PhieuChotGia;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.KhoanUngTruocRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.PhieuChotGiaRepository;
import com.caphe.service.PhieuChotGiaService;
import com.caphe.util.SecurityUtils;
import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional
public class PhieuChotGiaServiceImpl implements PhieuChotGiaService {
  private final PhieuChotGiaRepository repository;
  private final DaiLyKyGuiRepository daiLyRepository;
  private final MuaVuRepository muaVuRepository;
  private final KhoanUngTruocRepository khoanUngTruocRepository;

  public PhieuChotGiaResponse create(PhieuChotGiaRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    SoDaiLyKyGui daiLy =
        daiLyRepository
            .findByIdAndNongHoId(request.daiLyId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId()));
    MuaVu muaVu =
        muaVuRepository
            .findByIdAndNongHoId(request.muaVuId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()));

    PhieuChotGia entity =
        PhieuChotGia.builder()
            .khoiLuongChotKg(request.khoiLuongChotKg())
            .donGiaDaiLyChot(request.donGiaDaiLyChot())
            .tongTienBan(request.tongTienBan())
            .tienGocCanTru(request.tienGocCanTru())
            .tienLaiPhatSinh(request.tienLaiPhatSinh())
            .tienThucLinh(request.tienThucLinh())
            .ngayChot(request.ngayChot())
            .daiLy(daiLy)
            .muaVu(muaVu)
            .build();
    PhieuChotGia saved = repository.save(entity);
    if (saved.getKhoiLuongChotKg() != null && saved.getKhoiLuongChotKg().compareTo(BigDecimal.ZERO) > 0) {
      adjustDealerStock(daiLy, saved.getKhoiLuongChotKg().negate());
    }
    deductDealerLoans(daiLy.getId(), request.tienGocCanTru());
    return toResponse(saved);
  }

  public PhieuChotGiaResponse update(UUID id, PhieuChotGiaRequest request) {
    PhieuChotGia entity = findEntity(id);
    SoDaiLyKyGui oldDaiLy = entity.getDaiLy();
    BigDecimal oldKg = entity.getKhoiLuongChotKg() != null ? entity.getKhoiLuongChotKg() : BigDecimal.ZERO;
    BigDecimal oldPrincipal = entity.getTienGocCanTru() != null ? entity.getTienGocCanTru() : BigDecimal.ZERO;
    apply(entity, request);
    PhieuChotGia saved = repository.save(entity);
    SoDaiLyKyGui newDaiLy = saved.getDaiLy();
    BigDecimal newKg = saved.getKhoiLuongChotKg() != null ? saved.getKhoiLuongChotKg() : BigDecimal.ZERO;
    BigDecimal newPrincipal = saved.getTienGocCanTru() != null ? saved.getTienGocCanTru() : BigDecimal.ZERO;
    if (oldDaiLy != null && newDaiLy != null && oldDaiLy.getId().equals(newDaiLy.getId())) {
      adjustDealerStock(newDaiLy, oldKg.subtract(newKg));
      int cmp = newPrincipal.compareTo(oldPrincipal);
      if (cmp > 0) {
        deductDealerLoans(newDaiLy.getId(), newPrincipal.subtract(oldPrincipal));
      } else if (cmp < 0) {
        restoreDealerLoans(newDaiLy.getId(), oldPrincipal.subtract(newPrincipal));
      }
    } else {
      adjustDealerStock(oldDaiLy, oldKg);
      adjustDealerStock(newDaiLy, newKg.negate());
      if (oldDaiLy != null) {
        restoreDealerLoans(oldDaiLy.getId(), oldPrincipal);
      }
      if (newDaiLy != null) {
        deductDealerLoans(newDaiLy.getId(), newPrincipal);
      }
    }
    return toResponse(saved);
  }

  public void delete(UUID id) {
    PhieuChotGia entity = findEntity(id);
    BigDecimal restoredKg = entity.getKhoiLuongChotKg() != null ? entity.getKhoiLuongChotKg() : BigDecimal.ZERO;
    adjustDealerStock(entity.getDaiLy(), restoredKg);
    if (entity.getDaiLy() != null) {
      restoreDealerLoans(entity.getDaiLy().getId(), entity.getTienGocCanTru());
    }
    repository.delete(entity);
  }

  private void deductDealerLoans(UUID daiLyId, BigDecimal amount) {
    if (daiLyId == null || amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
      return;
    }
    BigDecimal remaining = amount;
    for (KhoanUngTruoc adv : khoanUngTruocRepository.findByDaiLyIdOrderByNgayUngAsc(daiLyId)) {
      if (remaining.compareTo(BigDecimal.ZERO) <= 0) break;
      BigDecimal cur = adv.getDuNoConLai() != null ? adv.getDuNoConLai() : adv.getSoTienGoc();
      if (cur != null && cur.compareTo(BigDecimal.ZERO) > 0) {
        BigDecimal deduct = cur.min(remaining);
        BigDecimal next = cur.subtract(deduct);
        if (next.compareTo(BigDecimal.ZERO) <= 0) {
          adv.setDuNoConLai(BigDecimal.ZERO);
          adv.setDaTatToan(true);
        } else {
          adv.setDuNoConLai(next);
        }
        khoanUngTruocRepository.save(adv);
        remaining = remaining.subtract(deduct);
      }
    }
  }

  private void restoreDealerLoans(UUID daiLyId, BigDecimal amount) {
    if (daiLyId == null || amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
      return;
    }
    BigDecimal remaining = amount;
    for (KhoanUngTruoc adv : khoanUngTruocRepository.findByDaiLyIdOrderByNgayUngDesc(daiLyId)) {
      if (remaining.compareTo(BigDecimal.ZERO) <= 0) break;
      BigDecimal cap = adv.getSoTienGoc() != null ? adv.getSoTienGoc() : BigDecimal.ZERO;
      BigDecimal cur = adv.getDuNoConLai() != null ? adv.getDuNoConLai() : BigDecimal.ZERO;
      BigDecimal room = cap.subtract(cur);
      if (room.compareTo(BigDecimal.ZERO) > 0) {
        BigDecimal restore = room.min(remaining);
        adv.setDuNoConLai(cur.add(restore));
        adv.setDaTatToan(false);
        khoanUngTruocRepository.save(adv);
        remaining = remaining.subtract(restore);
      }
    }
  }

  private void adjustDealerStock(SoDaiLyKyGui daiLy, BigDecimal delta) {
    if (daiLy == null || delta == null || delta.compareTo(BigDecimal.ZERO) == 0) return;
    BigDecimal current =
        daiLy.getTongTonKhoNguyenKg() != null ? daiLy.getTongTonKhoNguyenKg() : BigDecimal.ZERO;
    BigDecimal next = current.add(delta);
    daiLy.setTongTonKhoNguyenKg(next.compareTo(BigDecimal.ZERO) < 0 ? BigDecimal.ZERO : next);
    daiLyRepository.save(daiLy);
  }

  public PhieuChotGiaResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  public List<PhieuChotGiaResponse> getAll() {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository.findByMuaVuNongHoId(nongHoId).stream().map(this::toResponse).toList();
  }

  private PhieuChotGia findEntity(UUID id) {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository
        .findByIdAndMuaVuNongHoId(id, nongHoId)
        .orElseThrow(() -> new ResourceNotFoundException("PhieuChotGia", id));
  }

  private void apply(PhieuChotGia entity, PhieuChotGiaRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    SoDaiLyKyGui daiLy =
        daiLyRepository
            .findByIdAndNongHoId(request.daiLyId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId()));
    MuaVu muaVu =
        muaVuRepository
            .findByIdAndNongHoId(request.muaVuId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()));

    entity.setKhoiLuongChotKg(request.khoiLuongChotKg());
    entity.setDonGiaDaiLyChot(request.donGiaDaiLyChot());
    entity.setTongTienBan(request.tongTienBan());
    entity.setTienGocCanTru(request.tienGocCanTru());
    entity.setTienLaiPhatSinh(request.tienLaiPhatSinh());
    entity.setTienThucLinh(request.tienThucLinh());
    entity.setNgayChot(request.ngayChot());
    entity.setDaiLy(daiLy);
    entity.setMuaVu(muaVu);
  }

  private PhieuChotGiaResponse toResponse(PhieuChotGia entity) {
    return new PhieuChotGiaResponse(
        entity.getId(),
        entity.getKhoiLuongChotKg(),
        entity.getDonGiaDaiLyChot(),
        entity.getTongTienBan(),
        entity.getTienGocCanTru(),
        entity.getTienLaiPhatSinh(),
        entity.getTienThucLinh(),
        entity.getNgayChot(),
        entity.getDaiLy() == null ? null : entity.getDaiLy().getId(),
        entity.getMuaVu() == null ? null : entity.getMuaVu().getId());
  }
}
