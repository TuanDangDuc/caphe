package com.caphe.service;

import com.caphe.dto.DaiLyKyGuiRequest;
import com.caphe.dto.DaiLyKyGuiResponse;
import java.util.List;

public interface DaiLyKyGuiService {
  DaiLyKyGuiResponse create(DaiLyKyGuiRequest request);

  DaiLyKyGuiResponse update(Long id, DaiLyKyGuiRequest request);

  void delete(Long id);

  DaiLyKyGuiResponse getById(Long id);

  List<DaiLyKyGuiResponse> getAll();
}
