package com.caphe.service;

import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import java.util.List;

public interface PhieuCanTruDotapService {
  PhieuCanTruDotapResponse create(PhieuCanTruDotapRequest request);

  PhieuCanTruDotapResponse update(Long id, PhieuCanTruDotapRequest request);

  void delete(Long id);

  PhieuCanTruDotapResponse getById(Long id);

  List<PhieuCanTruDotapResponse> getAll();
}
