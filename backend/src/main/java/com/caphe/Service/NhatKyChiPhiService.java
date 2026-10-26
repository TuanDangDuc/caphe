package com.caphe.service;
import java.util.UUID;
import com.caphe.dto.NhatKyChiPhiRequest;
import com.caphe.dto.NhatKyChiPhiResponse;
import java.util.List;

public interface NhatKyChiPhiService {
  NhatKyChiPhiResponse create(NhatKyChiPhiRequest request);

  NhatKyChiPhiResponse update(UUID id, NhatKyChiPhiRequest request);

  void delete(UUID id);

  NhatKyChiPhiResponse getById(UUID id);

  List<NhatKyChiPhiResponse> getAll();
}
