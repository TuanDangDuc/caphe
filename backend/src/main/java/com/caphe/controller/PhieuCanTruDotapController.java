package com.caphe.controller;
import java.util.UUID;
import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import com.caphe.service.PhieuCanTruDotapService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/phieu-can-tru-dotap")
@RequiredArgsConstructor
public class PhieuCanTruDotapController {
  private final PhieuCanTruDotapService service;

  @PostMapping
  public ResponseEntity<PhieuCanTruDotapResponse> create(
      @Valid @RequestBody PhieuCanTruDotapRequest request) {
    var response = service.create(request);
    return ResponseEntity.created(URI.create("/api/phieu-can-tru-dotap/" + response.id()))
        .body(response);
  }

  @PutMapping("/{id}")
  public PhieuCanTruDotapResponse update(
      @PathVariable UUID id, @Valid @RequestBody PhieuCanTruDotapRequest request) {
    return service.update(id, request);
  }

  @DeleteMapping("/{id}")
  public ResponseEntity<Void> delete(@PathVariable UUID id) {
    service.delete(id);
    return ResponseEntity.noContent().build();
  }

  @GetMapping("/{id}")
  public PhieuCanTruDotapResponse getById(@PathVariable UUID id) {
    return service.getById(id);
  }

  @GetMapping
  public List<PhieuCanTruDotapResponse> getAll() {
    return service.getAll();
  }
}
