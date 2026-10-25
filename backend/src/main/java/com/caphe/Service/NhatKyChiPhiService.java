package com.caphe.service;

import com.caphe.dto.NhatKyChiPhiRequest;
import com.caphe.dto.NhatKyChiPhiResponse;
import java.util.List;

public interface NhatKyChiPhiService {
  NhatKyChiPhiResponse create(NhatKyChiPhiRequest request);

  NhatKyChiPhiResponse update(Long id, NhatKyChiPhiRequest request);

  void delete(Long id);

  NhatKyChiPhiResponse getById(Long id);

  List<NhatKyChiPhiResponse> getAll();
}
