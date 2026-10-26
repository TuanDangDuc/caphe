package com.caphe.controller;
import java.util.UUID;
import com.caphe.dto.DaiLyKyGuiRequest;
import com.caphe.dto.DaiLyKyGuiResponse;
import com.caphe.service.DaiLyKyGuiService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/dai-ly-ky-gui")
@RequiredArgsConstructor
public class DaiLyKyGuiController {
  private final DaiLyKyGuiService service;

  @PostMapping
  public ResponseEntity<DaiLyKyGuiResponse> create(@Valid @RequestBody DaiLyKyGuiRequest request) {
    var response = service.create(request);
    return ResponseEntity.created(URI.create("/api/dai-ly-ky-gui/" + response.id())).body(response);
  }

  @PutMapping("/{id}")
  public DaiLyKyGuiResponse update(
      @PathVariable UUID id, @Valid @RequestBody DaiLyKyGuiRequest request) {
    return service.update(id, request);
  }

  @DeleteMapping("/{id}")
  public ResponseEntity<Void> delete(@PathVariable UUID id) {
    service.delete(id);
    return ResponseEntity.noContent().build();
  }

  @GetMapping("/{id}")
  public DaiLyKyGuiResponse getById(@PathVariable UUID id) {
    return service.getById(id);
  }

  @GetMapping
  public List<DaiLyKyGuiResponse> getAll() {
    return service.getAll();
  }
}
