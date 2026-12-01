package com.caphe.controller;

import com.caphe.service.CoffeePriceService;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/prices")
@RequiredArgsConstructor
public class CoffeePriceController {
    private final CoffeePriceService coffeePriceService;

    @GetMapping
    public Map<String, Object> getPrices() {
        return coffeePriceService.getSources();
    }

    @GetMapping("/{sourceId}/history")
    public List<Map<String, Object>> getHistory(
            @PathVariable String sourceId,
            @RequestParam(defaultValue = "30") int days) {
        return coffeePriceService.getHistory(sourceId, days);
    }
}
