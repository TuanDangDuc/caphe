package com.caphe.service;
import java.util.UUID;
import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import java.util.List;

public interface PhieuCanTruDotapService {
  PhieuCanTruDotapResponse create(PhieuCanTruDotapRequest request);

  PhieuCanTruDotapResponse update(UUID id, PhieuCanTruDotapRequest request);

  void delete(UUID id);

  PhieuCanTruDotapResponse getById(UUID id);

  List<PhieuCanTruDotapResponse> getAll();
}
