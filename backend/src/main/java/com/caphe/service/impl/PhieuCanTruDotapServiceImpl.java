package com.caphe.service.impl;
import java.util.UUID;
import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import com.caphe.entity.PhieuCanTruDotap;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.PhieuCanTruDotapRepository;
import com.caphe.service.PhieuCanTruDotapService;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class PhieuCanTruDotapServiceImpl implements PhieuCanTruDotapService {
  private final PhieuCanTruDotapRepository repository;
  private final MuaVuRepository muaVuRepository;
  private final DaiLyKyGuiRepository daiLyRepository;

  public PhieuCanTruDotapResponse create(PhieuCanTruDotapRequest request) {
    PhieuCanTruDotap entity =
        PhieuCanTruDotap.builder()
            .tongSoCanKg(request.tongSoCanKg())
            .coTruBi(request.coTruBi())
            .soLuongBao(request.soLuongBao())
            .trongLuongVoBao(request.trongLuongVoBao())
            .khoiLuongTinhKg(request.khoiLuongTinhKg())
            .doAmDoDuoc(request.doAmDoDuoc())
            .doTapDoDuoc(request.doTapDoDuoc())
            .soKyTruChuanBao(request.soKyTruChuanBao())
            .coDuDiTruChuan(request.coDuDiTruChuan())
            .soKyTruThucTe(request.soKyTruThucTe())
            .khoiLuongThucNhanKg(request.khoiLuongThucNhanKg())
            .donGiaGiaoDich(request.donGiaGiaoDich())
            .thanhTien(request.thanhTien())
            .loaiXuLy(request.loaiXuLy())
            .muaVu(
                muaVuRepository
                    .findById(request.muaVuId())
                    .orElseThrow(
                        () -> new ResourceNotFoundException("MuaVu", request.muaVuId())))
            .daiLy(
                daiLyRepository
                    .findById(request.daiLyId())
                    .orElseThrow(
                        () ->
                            new ResourceNotFoundException(
                                "SoDaiLyKyGui", request.daiLyId())))
            .build();
    return toResponse(repository.save(entity));
  }

  public PhieuCanTruDotapResponse update(UUID id, PhieuCanTruDotapRequest request) {
    PhieuCanTruDotap entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  public void delete(UUID id) {
    repository.delete(findEntity(id));
  }

  public PhieuCanTruDotapResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  public List<PhieuCanTruDotapResponse> getAll() {
    return repository.findAll().stream().map(this::toResponse).toList();
  }

  private PhieuCanTruDotap findEntity(UUID id) {
    return repository
        .findById(id)
        .orElseThrow(() -> new ResourceNotFoundException("PhieuCanTruDotap", id));
  }

  private void apply(PhieuCanTruDotap entity, PhieuCanTruDotapRequest request) {
    entity.setTongSoCanKg(request.tongSoCanKg());
    entity.setCoTruBi(request.coTruBi());
    entity.setSoLuongBao(request.soLuongBao());
    entity.setTrongLuongVoBao(request.trongLuongVoBao());
    entity.setKhoiLuongTinhKg(request.khoiLuongTinhKg());
    entity.setDoAmDoDuoc(request.doAmDoDuoc());
    entity.setDoTapDoDuoc(request.doTapDoDuoc());
    entity.setSoKyTruChuanBao(request.soKyTruChuanBao());
    entity.setCoDuDiTruChuan(request.coDuDiTruChuan());
    entity.setSoKyTruThucTe(request.soKyTruThucTe());
    entity.setKhoiLuongThucNhanKg(request.khoiLuongThucNhanKg());
    entity.setDonGiaGiaoDich(request.donGiaGiaoDich());
    entity.setThanhTien(request.thanhTien());
    entity.setLoaiXuLy(request.loaiXuLy());
    entity.setMuaVu(
        muaVuRepository
            .findById(request.muaVuId())
            .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId())));
    entity.setDaiLy(
        daiLyRepository
            .findById(request.daiLyId())
            .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId())));
  }

  private PhieuCanTruDotapResponse toResponse(PhieuCanTruDotap entity) {
    return new PhieuCanTruDotapResponse(
        entity.getId(),
        entity.getTongSoCanKg(),
        entity.getCoTruBi(),
        entity.getSoLuongBao(),
        entity.getTrongLuongVoBao(),
        entity.getKhoiLuongTinhKg(),
        entity.getDoAmDoDuoc(),
        entity.getDoTapDoDuoc(),
        entity.getSoKyTruChuanBao(),
        entity.getCoDuDiTruChuan(),
        entity.getSoKyTruThucTe(),
        entity.getKhoiLuongThucNhanKg(),
        entity.getDonGiaGiaoDich(),
        entity.getThanhTien(),
        entity.getLoaiXuLy(),
        entity.getMuaVu() == null ? null : entity.getMuaVu().getId(),
        entity.getDaiLy() == null ? null : entity.getDaiLy().getId());
  }
}
