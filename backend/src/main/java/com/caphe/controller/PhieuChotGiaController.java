package com.caphe.controller;
import java.util.UUID;
import com.caphe.dto.PhieuChotGiaRequest;
import com.caphe.dto.PhieuChotGiaResponse;
import com.caphe.service.PhieuChotGiaService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/phieu-chot-gia")
@RequiredArgsConstructor
public class PhieuChotGiaController {
  private final PhieuChotGiaService service;

  @PostMapping
  public ResponseEntity<PhieuChotGiaResponse> create(
      @Valid @RequestBody PhieuChotGiaRequest request) {
    var response = service.create(request);
    return ResponseEntity.created(URI.create("/api/phieu-chot-gia/" + response.id()))
        .body(response);
  }

  @PutMapping("/{id}")
  public PhieuChotGiaResponse update(
      @PathVariable UUID id, @Valid @RequestBody PhieuChotGiaRequest request) {
    return service.update(id, request);
  }

  @DeleteMapping("/{id}")
  public ResponseEntity<Void> delete(@PathVariable UUID id) {
    service.delete(id);
    return ResponseEntity.noContent().build();
  }

  @GetMapping("/{id}")
  public PhieuChotGiaResponse getById(@PathVariable UUID id) {
    return service.getById(id);
  }

  @GetMapping
  public List<PhieuChotGiaResponse> getAll() {
    return service.getAll();
  }
}
