package com.caphe.service;
import java.util.UUID;
import com.caphe.dto.KhoanUngTruocRequest;
import com.caphe.dto.KhoanUngTruocResponse;
import java.util.List;

public interface KhoanUngTruocService {
  KhoanUngTruocResponse create(KhoanUngTruocRequest request);

  KhoanUngTruocResponse update(UUID id, KhoanUngTruocRequest request);

  void delete(UUID id);

  KhoanUngTruocResponse getById(UUID id);

  List<KhoanUngTruocResponse> getAll();
}
