package com.caphe;

import com.caphe.entity.NongHo;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NhatKyChiPhiRepository;
import com.caphe.repository.NongHoRepository;
import com.caphe.service.FarmSnapshotService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.transaction.annotation.Transactional;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
class FarmSnapshotServiceTest {

    @Autowired
    private FarmSnapshotService farmSnapshotService;

    @Autowired
    private NongHoRepository nongHoRepository;

    @Autowired
    private MuaVuRepository muaVuRepository;

    @Autowired
    private NhatKyChiPhiRepository nhatKyChiPhiRepository;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Test
    void testSaveAndGetSnapshot() throws Exception {
        NongHo farmer = nongHoRepository.save(NongHo.builder()
                .soDienThoai("+84909000111")
                .build());
        String farmId = farmer.getId().toString();
        String snapshotJson = """
                {
                  "farmer": "Minh",
                  "garden": "Vườn Cư M'gar",
                  "seasons": [
                    {
                      "id": "mv-2026",
                      "ten": "Vụ 2026–2027",
                      "nam": 2026,
                      "trangThai": "Đang canh tác",
                      "mucTieuTuoiKg": 5000
                    }
                  ],
                  "expenses": [
                    {
                      "id": "cp-1",
                      "vuId": "mv-2026",
                      "loai": "Phân bón",
                      "giaiDoan": "Bón phân lần 1",
                      "ngay": "2026-08-01",
                      "soLuong": 10,
                      "donGia": 50000,
                      "donVi": "bao",
                      "ghiChu": "NPK"
                    }
                  ]
                }
                """;

        farmSnapshotService.saveSnapshot(farmId, snapshotJson);

        Optional<String> result = farmSnapshotService.getSnapshot(farmId);
        assertTrue(result.isPresent());
        JsonNode root = objectMapper.readTree(result.get());
        assertEquals("Minh", root.get("farmer").asText());
        assertEquals("Vườn Cư M'gar", root.get("garden").asText());
        assertEquals(1, root.get("seasons").size());
        assertEquals(1, root.get("expenses").size());
        assertEquals("Phân bón", root.get("expenses").get(0).get("loai").asText());
        assertEquals(10.0, root.get("expenses").get(0).get("soLuong").asDouble());
        assertEquals(1, muaVuRepository.findByNongHoId(farmer.getId()).size());
        assertEquals(1, nhatKyChiPhiRepository.findByMuaVuNongHoId(farmer.getId()).size());
    }

    @Test
    void testGetNonExistentAndEmptyFarmerSnapshotReturnsEmpty() {
        Optional<String> missing = farmSnapshotService.getSnapshot(UUID.randomUUID().toString());
        assertTrue(missing.isEmpty());

        NongHo brandNewFarmer = nongHoRepository.save(NongHo.builder()
                .soDienThoai("+84909000222")
                .build());
        Optional<String> emptyNewFarmer = farmSnapshotService.getSnapshot(brandNewFarmer.getId().toString());
        assertTrue(emptyNewFarmer.isEmpty());
    }
}
