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
    if (request.tienGocCanTru() != null && request.tienGocCanTru().compareTo(BigDecimal.ZERO) > 0) {
      BigDecimal remainingDeduction = request.tienGocCanTru();
      List<KhoanUngTruoc> advances =
          khoanUngTruocRepository.findByDaiLyIdOrderByNgayUngAsc(daiLy.getId());
      for (KhoanUngTruoc adv : advances) {
        if (remainingDeduction.compareTo(BigDecimal.ZERO) <= 0) {
          break;
        }
        BigDecimal curDuNo =
            adv.getDuNoConLai() != null ? adv.getDuNoConLai() : adv.getSoTienGoc();
        if (curDuNo != null && curDuNo.compareTo(BigDecimal.ZERO) > 0) {
          BigDecimal deduct = curDuNo.min(remainingDeduction);
          BigDecimal newDuNo = curDuNo.subtract(deduct);
          if (newDuNo.compareTo(BigDecimal.ZERO) <= 0) {
            adv.setDuNoConLai(BigDecimal.ZERO);
            adv.setDaTatToan(true);
          } else {
            adv.setDuNoConLai(newDuNo);
          }
          khoanUngTruocRepository.save(adv);
          remainingDeduction = remainingDeduction.subtract(deduct);
        }
      }
    }
    return toResponse(saved);
  }

  public PhieuChotGiaResponse update(UUID id, PhieuChotGiaRequest request) {
    PhieuChotGia entity = findEntity(id);
    SoDaiLyKyGui oldDaiLy = entity.getDaiLy();
    BigDecimal oldKg = entity.getKhoiLuongChotKg() != null ? entity.getKhoiLuongChotKg() : BigDecimal.ZERO;
    apply(entity, request);
    PhieuChotGia saved = repository.save(entity);
    SoDaiLyKyGui newDaiLy = saved.getDaiLy();
    BigDecimal newKg = saved.getKhoiLuongChotKg() != null ? saved.getKhoiLuongChotKg() : BigDecimal.ZERO;
    if (oldDaiLy != null && newDaiLy != null && oldDaiLy.getId().equals(newDaiLy.getId())) {
      adjustDealerStock(newDaiLy, oldKg.subtract(newKg));
    } else {
      adjustDealerStock(oldDaiLy, oldKg);
      adjustDealerStock(newDaiLy, newKg.negate());
    }
    return toResponse(saved);
  }

  public void delete(UUID id) {
    PhieuChotGia entity = findEntity(id);
    BigDecimal restoredKg = entity.getKhoiLuongChotKg() != null ? entity.getKhoiLuongChotKg() : BigDecimal.ZERO;
    adjustDealerStock(entity.getDaiLy(), restoredKg);
    repository.delete(entity);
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
