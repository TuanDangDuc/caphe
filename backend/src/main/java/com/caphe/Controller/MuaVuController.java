package com.caphe.controller;

import com.caphe.dto.MuaVuRequest;
import com.caphe.dto.MuaVuResponse;
import com.caphe.service.MuaVuService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/mua-vu")
@RequiredArgsConstructor
public class MuaVuController {
  private final MuaVuService service;

  @PostMapping
  public ResponseEntity<MuaVuResponse> create(@Valid @RequestBody MuaVuRequest request) {
    var response = service.create(request);
    return ResponseEntity.created(URI.create("/api/mua-vu/" + response.id())).body(response);
  }

  @PutMapping("/{id}")
  public MuaVuResponse update(@PathVariable Long id, @Valid @RequestBody MuaVuRequest request) {
    return service.update(id, request);
  }

  @DeleteMapping("/{id}")
  public ResponseEntity<Void> delete(@PathVariable Long id) {
    service.delete(id);
    return ResponseEntity.noContent().build();
  }

  @GetMapping("/{id}")
  public MuaVuResponse getById(@PathVariable Long id) {
    return service.getById(id);
  }

  @GetMapping
  public List<MuaVuResponse> getAll() {
    return service.getAll();
  }
}
