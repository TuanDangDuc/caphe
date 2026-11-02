package com.caphe.service;
import java.util.UUID;
import com.caphe.dto.DaiLyKyGuiRequest;
import com.caphe.dto.DaiLyKyGuiResponse;
import java.util.List;

public interface DaiLyKyGuiService {
  DaiLyKyGuiResponse create(DaiLyKyGuiRequest request);

  DaiLyKyGuiResponse update(UUID id, DaiLyKyGuiRequest request);

  void delete(UUID id);

  DaiLyKyGuiResponse getById(UUID id);

  List<DaiLyKyGuiResponse> getAll();
}
