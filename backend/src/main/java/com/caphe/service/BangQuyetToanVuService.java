package com.caphe.service;

import com.caphe.dto.BangQuyetToanVuRequest;
import com.caphe.dto.BangQuyetToanVuResponse;
import java.util.List;
import java.util.UUID;

public interface BangQuyetToanVuService {
  BangQuyetToanVuResponse create(BangQuyetToanVuRequest request);

  BangQuyetToanVuResponse update(UUID id, BangQuyetToanVuRequest request);

  void delete(UUID id);

  BangQuyetToanVuResponse getById(UUID id);

  List<BangQuyetToanVuResponse> getAll();
}
