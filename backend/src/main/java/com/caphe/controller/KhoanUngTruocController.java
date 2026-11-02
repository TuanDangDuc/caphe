package com.caphe.controller;
import java.util.UUID;
import com.caphe.dto.KhoanUngTruocRequest;
import com.caphe.dto.KhoanUngTruocResponse;
import com.caphe.service.KhoanUngTruocService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/khoan-ung-truoc")
@RequiredArgsConstructor
public class KhoanUngTruocController {
  private final KhoanUngTruocService service;

  @PostMapping
  public ResponseEntity<KhoanUngTruocResponse> create(
      @Valid @RequestBody KhoanUngTruocRequest request) {
    var response = service.create(request);
    return ResponseEntity.created(URI.create("/api/khoan-ung-truoc/" + response.id()))
        .body(response);
  }

  @PutMapping("/{id}")
  public KhoanUngTruocResponse update(
      @PathVariable UUID id, @Valid @RequestBody KhoanUngTruocRequest request) {
    return service.update(id, request);
  }

  @DeleteMapping("/{id}")
  public ResponseEntity<Void> delete(@PathVariable UUID id) {
    service.delete(id);
    return ResponseEntity.noContent().build();
  }

  @GetMapping("/{id}")
  public KhoanUngTruocResponse getById(@PathVariable UUID id) {
    return service.getById(id);
  }

  @GetMapping
  public List<KhoanUngTruocResponse> getAll() {
    return service.getAll();
  }
}
