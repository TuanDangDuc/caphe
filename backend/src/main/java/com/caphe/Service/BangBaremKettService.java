package com.caphe.service;

import com.caphe.dto.BangBaremKettRequest;
import com.caphe.dto.BangBaremKettResponse;
import java.util.List;

public interface BangBaremKettService {
  BangBaremKettResponse create(BangBaremKettRequest request);

  BangBaremKettResponse update(Long id, BangBaremKettRequest request);

  void delete(Long id);

  BangBaremKettResponse getById(Long id);

  List<BangBaremKettResponse> getAll();
}
