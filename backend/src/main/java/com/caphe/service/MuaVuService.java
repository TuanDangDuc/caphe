package com.caphe.service;

import com.caphe.dto.MuaVuRequest;
import com.caphe.dto.MuaVuResponse;
import java.util.List;

public interface MuaVuService {
  MuaVuResponse create(MuaVuRequest request);

  MuaVuResponse update(Long id, MuaVuRequest request);

  void delete(Long id);

  MuaVuResponse getById(Long id);

  List<MuaVuResponse> getAll();
}
