package com.caphe.service;
import java.util.UUID;
import com.caphe.dto.MuaVuRequest;
import com.caphe.dto.MuaVuResponse;
import java.util.List;

public interface MuaVuService {
  MuaVuResponse create(MuaVuRequest request);

  MuaVuResponse update(UUID id, MuaVuRequest request);

  void delete(UUID id);

  MuaVuResponse getById(UUID id);

  List<MuaVuResponse> getAll();
}
