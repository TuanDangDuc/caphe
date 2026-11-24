package com.caphe.controller;
import java.util.UUID;
import com.caphe.dto.BangBaremKettRequest;
import com.caphe.dto.BangBaremKettResponse;
import com.caphe.service.BangBaremKettService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/bang-barem-kett")
@RequiredArgsConstructor
public class BangBaremKettController {
  private final BangBaremKettService service;

  @PreAuthorize("hasRole('ADMIN')")
  @PostMapping
  public ResponseEntity<BangBaremKettResponse> create(
      @Valid @RequestBody BangBaremKettRequest request) {
    var response = service.create(request);
    return ResponseEntity.created(URI.create("/api/bang-barem-kett/" + response.id()))
        .body(response);
  }

  @PreAuthorize("hasRole('ADMIN')")
  @PutMapping("/{id}")
  public BangBaremKettResponse update(
      @PathVariable UUID id, @Valid @RequestBody BangBaremKettRequest request) {
    return service.update(id, request);
  }

  @PreAuthorize("hasRole('ADMIN')")
  @DeleteMapping("/{id}")
  public ResponseEntity<Void> delete(@PathVariable UUID id) {
    service.delete(id);
    return ResponseEntity.noContent().build();
  }

  @GetMapping("/{id}")
  public BangBaremKettResponse getById(@PathVariable UUID id) {
    return service.getById(id);
  }

  @GetMapping
  public List<BangBaremKettResponse> getAll() {
    return service.getAll();
  }
}
