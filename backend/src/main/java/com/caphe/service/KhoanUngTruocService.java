package com.caphe.service;

import com.caphe.dto.KhoanUngTruocRequest;
import com.caphe.dto.KhoanUngTruocResponse;
import java.util.List;

public interface KhoanUngTruocService {
  KhoanUngTruocResponse create(KhoanUngTruocRequest request);

  KhoanUngTruocResponse update(Long id, KhoanUngTruocRequest request);

  void delete(Long id);

  KhoanUngTruocResponse getById(Long id);

  List<KhoanUngTruocResponse> getAll();
}
