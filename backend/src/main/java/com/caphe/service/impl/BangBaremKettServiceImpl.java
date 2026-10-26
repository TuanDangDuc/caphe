package com.caphe.service.impl;

import com.caphe.dto.BangBaremKettRequest;
import com.caphe.dto.BangBaremKettResponse;
import com.caphe.entity.BangBaremKett;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.BangBaremKettRepository;
import com.caphe.service.BangBaremKettService;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class BangBaremKettServiceImpl implements BangBaremKettService {
  private final BangBaremKettRepository repository;

  public BangBaremKettResponse create(BangBaremKettRequest request) {
    BangBaremKett entity =
        BangBaremKett.builder()
            .doAmNguyen(request.doAmNguyen())
            .phanLeThapPhan(request.phanLeThapPhan())
            .tyLeTruPhanTram(request.tyLeTruPhanTram())
            .build();
    return toResponse(repository.save(entity));
  }

  public BangBaremKettResponse update(Long id, BangBaremKettRequest request) {
    BangBaremKett entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  public void delete(Long id) {
    repository.delete(findEntity(id));
  }

  public BangBaremKettResponse getById(Long id) {
    return toResponse(findEntity(id));
  }

  public List<BangBaremKettResponse> getAll() {
    return repository.findAll().stream().map(this::toResponse).toList();
  }

  private BangBaremKett findEntity(Long id) {
    return repository
        .findById(id)
        .orElseThrow(() -> new ResourceNotFoundException("BangBaremKett", id));
  }

  private void apply(BangBaremKett entity, BangBaremKettRequest request) {
    entity.setDoAmNguyen(request.doAmNguyen());
    entity.setPhanLeThapPhan(request.phanLeThapPhan());
    entity.setTyLeTruPhanTram(request.tyLeTruPhanTram());
  }

  private BangBaremKettResponse toResponse(BangBaremKett entity) {
    return new BangBaremKettResponse(
        entity.getId(),
        entity.getDoAmNguyen(),
        entity.getPhanLeThapPhan(),
        entity.getTyLeTruPhanTram());
  }
}
