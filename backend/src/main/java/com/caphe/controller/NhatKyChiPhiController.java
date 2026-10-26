package com.caphe.controller;

import com.caphe.dto.NhatKyChiPhiRequest;
import com.caphe.dto.NhatKyChiPhiResponse;
import com.caphe.service.NhatKyChiPhiService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/nhat-ky-chi-phi")
@RequiredArgsConstructor
public class NhatKyChiPhiController {
  private final NhatKyChiPhiService service;

  @PostMapping
  public ResponseEntity<NhatKyChiPhiResponse> create(
      @Valid @RequestBody NhatKyChiPhiRequest request) {
    var response = service.create(request);
    return ResponseEntity.created(URI.create("/api/nhat-ky-chi-phi/" + response.id()))
        .body(response);
  }

  @PutMapping("/{id}")
  public NhatKyChiPhiResponse update(
      @PathVariable Long id, @Valid @RequestBody NhatKyChiPhiRequest request) {
    return service.update(id, request);
  }

  @DeleteMapping("/{id}")
  public ResponseEntity<Void> delete(@PathVariable Long id) {
    service.delete(id);
    return ResponseEntity.noContent().build();
  }

  @GetMapping("/{id}")
  public NhatKyChiPhiResponse getById(@PathVariable Long id) {
    return service.getById(id);
  }

  @GetMapping
  public List<NhatKyChiPhiResponse> getAll() {
    return service.getAll();
  }
}
