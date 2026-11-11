package com.caphe.controller;

import com.caphe.dto.BangQuyetToanVuRequest;
import com.caphe.dto.BangQuyetToanVuResponse;
import com.caphe.service.BangQuyetToanVuService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/bang-quyet-toan-vu")
@RequiredArgsConstructor
public class BangQuyetToanVuController {
  private final BangQuyetToanVuService service;

  @PostMapping
  public ResponseEntity<BangQuyetToanVuResponse> create(
      @Valid @RequestBody BangQuyetToanVuRequest request) {
    var response = service.create(request);
    return ResponseEntity.created(URI.create("/api/bang-quyet-toan-vu/" + response.id()))
        .body(response);
  }

  @PutMapping("/{id}")
  public BangQuyetToanVuResponse update(
      @PathVariable UUID id, @Valid @RequestBody BangQuyetToanVuRequest request) {
    return service.update(id, request);
  }

  @DeleteMapping("/{id}")
  public ResponseEntity<Void> delete(@PathVariable UUID id) {
    service.delete(id);
    return ResponseEntity.noContent().build();
  }

  @GetMapping("/{id}")
  public BangQuyetToanVuResponse getById(@PathVariable UUID id) {
    return service.getById(id);
  }

  @GetMapping
  public List<BangQuyetToanVuResponse> getAll() {
    return service.getAll();
  }
}
