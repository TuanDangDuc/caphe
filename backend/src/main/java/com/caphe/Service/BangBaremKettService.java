package com.caphe.service;
import java.util.UUID;
import com.caphe.dto.BangBaremKettRequest;
import com.caphe.dto.BangBaremKettResponse;
import java.util.List;

public interface BangBaremKettService {
  BangBaremKettResponse create(BangBaremKettRequest request);

  BangBaremKettResponse update(UUID id, BangBaremKettRequest request);

  void delete(UUID id);

  BangBaremKettResponse getById(UUID id);

  List<BangBaremKettResponse> getAll();
}
