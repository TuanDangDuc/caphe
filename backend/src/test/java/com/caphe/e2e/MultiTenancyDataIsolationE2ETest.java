package com.caphe.e2e;

import com.caphe.entity.*;
import com.caphe.repository.*;
import com.caphe.service.JwtService;
import com.fasterxml.jackson.core.JsonGenerator;
import com.fasterxml.jackson.core.JsonParser;
import com.fasterxml.jackson.databind.DeserializationContext;
import com.fasterxml.jackson.databind.JsonDeserializer;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.JsonSerializer;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializerProvider;
import com.fasterxml.jackson.databind.module.SimpleModule;
import jakarta.servlet.Filter;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * E2E tests verifying R4.1 Backend Multi-Tenancy Data Isolation
 * Enforces that authenticated requests are strictly scoped to caller's nongHoId,
 * preventing cross-tenant access to MuaVu, SoDaiLyKyGui, KhoanUngTruoc, PhieuCanTruDotap,
 * BangQuyetToanVu, and FarmSnapshot.
 */
@SpringBootTest
public class MultiTenancyDataIsolationE2ETest {

    @Autowired
    private WebApplicationContext webApplicationContext;

    @Autowired
    private NongHoRepository nongHoRepository;

    @Autowired
    private MuaVuRepository muaVuRepository;

    @Autowired
    private DaiLyKyGuiRepository daiLyKyGuiRepository;

    @Autowired
    private KhoanUngTruocRepository khoanUngTruocRepository;

    @Autowired
    private PhieuCanTruDotapRepository phieuCanTruDotapRepository;

    @Autowired
    private PhieuChotGiaRepository phieuChotGiaRepository;

    @Autowired
    private BangQuyetToanVuRepository bangQuyetToanVuRepository;

    @Autowired
    private FarmSnapshotRepository farmSnapshotRepository;

    @Autowired
    private JwtService jwtService;

    private final ObjectMapper objectMapper = createObjectMapper();

    private static ObjectMapper createObjectMapper() {
        ObjectMapper mapper = new ObjectMapper();
        SimpleModule dateModule = new SimpleModule();
        dateModule.addSerializer(LocalDate.class, new JsonSerializer<LocalDate>() {
            @Override
            public void serialize(LocalDate value, JsonGenerator gen, SerializerProvider serializers) throws IOException {
                gen.writeString(value.toString());
            }
        });
        dateModule.addDeserializer(LocalDate.class, new JsonDeserializer<LocalDate>() {
            @Override
            public LocalDate deserialize(JsonParser p, DeserializationContext ctxt) throws IOException {
                return LocalDate.parse(p.getText());
            }
        });
        mapper.registerModule(dateModule);
        return mapper;
    }

    private MockMvc mockMvc;
    private NongHo tenant1;
    private NongHo tenant2;
    private String token1;
    private String token2;

    private MuaVu tenant1MuaVu;
    private SoDaiLyKyGui tenant1DaiLy;
    private KhoanUngTruoc tenant1KhoanUng;
    private PhieuCanTruDotap tenant1PhieuCan;
    private BangQuyetToanVu tenant1BangQuyetToan;

    @BeforeEach
    void setUp() {
        Filter securityFilter = webApplicationContext.getBean("springSecurityFilterChain", Filter.class);
        mockMvc = MockMvcBuilders.webAppContextSetup(webApplicationContext)
                .addFilters(securityFilter)
                .build();

        // Clean child tables first
        farmSnapshotRepository.deleteAll();
        bangQuyetToanVuRepository.deleteAll();
        phieuChotGiaRepository.deleteAll();
        phieuCanTruDotapRepository.deleteAll();
        khoanUngTruocRepository.deleteAll();
        daiLyKyGuiRepository.deleteAll();
        muaVuRepository.deleteAll();

        // Setup Tenant 1
        tenant1 = nongHoRepository.findBySoDienThoai("0901111111").orElseGet(() ->
                nongHoRepository.save(NongHo.builder()
                        .hoTen("Nông hộ Nguyễn Văn Một")
                        .soDienThoai("0901111111")
                        .khuVuc("Cư M'gar, Đắk Lắk")
                        .build()));
        token1 = jwtService.generateToken(tenant1);

        // Setup Tenant 2
        tenant2 = nongHoRepository.findBySoDienThoai("0902222222").orElseGet(() ->
                nongHoRepository.save(NongHo.builder()
                        .hoTen("Nông hộ Trần Văn Hai")
                        .soDienThoai("0902222222")
                        .khuVuc("Buôn Hồ, Đắk Lắk")
                        .build()));
        token2 = jwtService.generateToken(tenant2);

        // Populate records owned by Tenant 1
        tenant1MuaVu = muaVuRepository.save(MuaVu.builder()
                .nongHo(tenant1)
                .tenMuaVu("Vụ Cà Phê Tenant 1 - 2026")
                .namCanhTac(2026)
                .tongCaTuoiKg(BigDecimal.valueOf(10000))
                .trangThai("Đang thu hoạch")
                .build());

        tenant1DaiLy = daiLyKyGuiRepository.save(SoDaiLyKyGui.builder()
                .nongHo(tenant1)
                .tenDaiLy("Đại lý Riêng Của Tenant 1")
                .soDienThoai("0918000001")
                .trangThaiSo("Đang hoạt động")
                .build());

        tenant1KhoanUng = khoanUngTruocRepository.save(KhoanUngTruoc.builder()
                .daiLy(tenant1DaiLy)
                .loaiUng("Tiền mặt")
                .soTienGoc(BigDecimal.valueOf(20000000))
                .ngayUng(LocalDate.of(2026, 10, 1))
                .daTatToan(false)
                .build());

        tenant1PhieuCan = phieuCanTruDotapRepository.save(PhieuCanTruDotap.builder()
                .muaVu(tenant1MuaVu)
                .daiLy(tenant1DaiLy)
                .tongSoCanKg(BigDecimal.valueOf(1500))
                .khoiLuongThucNhanKg(BigDecimal.valueOf(1470))
                .thanhTien(BigDecimal.valueOf(160000000))
                .ngayCan(LocalDate.of(2026, 11, 14))
                .build());

        tenant1BangQuyetToan = bangQuyetToanVuRepository.save(BangQuyetToanVu.builder()
                .muaVu(tenant1MuaVu)
                .tenVu("Quyết toán Vụ Tenant 1")
                .calculatedAt(Instant.now())
                .totalProductionCost(BigDecimal.valueOf(80000000))
                .totalSeasonValue(BigDecimal.valueOf(250000000))
                .realizedNetProfit(BigDecimal.valueOf(170000000))
                .build());

        farmSnapshotRepository.save(FarmSnapshot.builder()
                .farmId(tenant1.getId().toString())
                .snapshotData("{\"tenant\":\"tenant1_secret_data\"}")
                .updatedAt(Instant.now())
                .build());
    }

    // ==========================================
    // Tier 1 - Unauthenticated Security Gates
    // ==========================================

    @Test
    @DisplayName("Tier 1 - Unauthenticated requests across all business endpoints strictly rejected (401/403)")
    void testUnauthenticatedRequestsBlockedAcrossEndpoints() throws Exception {
        String[] endpoints = new String[]{
                "/api/mua-vu",
                "/api/dai-ly-ky-gui",
                "/api/khoan-ung-truoc",
                "/api/phieu-can-tru-dotap",
                "/api/phieu-chot-gia",
                "/api/bang-quyet-toan-vu",
                "/api/nong-ho/" + tenant1.getId() + "/snapshot"
        };

        for (String endpoint : endpoints) {
            mockMvc.perform(get(endpoint))
                    .andExpect(result -> {
                        int code = result.getResponse().getStatus();
                        assertThat(code)
                                .withFailMessage("Endpoint %s allowed unauthenticated access (HTTP %d)", endpoint, code)
                                .isIn(401, 403);
                    });
        }
    }

    @Test
    @DisplayName("Tier 1 - Requests with invalid or malformed JWT token rejected (401/403)")
    void testInvalidTokenRejectedAcrossEndpoints() throws Exception {
        String invalidToken = "Bearer eyJhbGciOiJIUzI1NiJ9.invalid.payload";

        mockMvc.perform(get("/api/mua-vu")
                        .header("Authorization", invalidToken))
                .andExpect(result -> assertThat(result.getResponse().getStatus()).isIn(401, 403));

        mockMvc.perform(get("/api/nong-ho/" + tenant1.getId() + "/snapshot")
                        .header("Authorization", invalidToken))
                .andExpect(result -> assertThat(result.getResponse().getStatus()).isIn(401, 403));
    }

    // ==========================================
    // Tier 2 - Cross-Tenant Boundary Violations
    // ==========================================

    @Test
    @DisplayName("Tier 2 - Cross-Tenant MuaVu: Tenant 2 cannot view, update, or delete Tenant 1's MuaVu")
    void testCrossTenantIsolationMuaVu() throws Exception {
        // Tenant 2 attempts GET by Tenant 1 ID
        mockMvc.perform(get("/api/mua-vu/" + tenant1MuaVu.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to view Tenant 1's MuaVu!")
                        .isIn(403, 404));

        // Tenant 2 attempts PUT on Tenant 1 MuaVu
        String putBody = "{\"tenMuaVu\":\"Hijacked Season\",\"nongHoId\":\"" + tenant2.getId() + "\"}";
        mockMvc.perform(put("/api/mua-vu/" + tenant1MuaVu.getId())
                        .header("Authorization", "Bearer " + token2)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(putBody))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to update Tenant 1's MuaVu!")
                        .isIn(403, 404));

        // Tenant 2 attempts DELETE on Tenant 1 MuaVu
        mockMvc.perform(delete("/api/mua-vu/" + tenant1MuaVu.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to delete Tenant 1's MuaVu!")
                        .isIn(403, 404));

        // Tenant 2 GET all MuaVu -> list must not contain Tenant 1's MuaVu
        MvcResult listResult = mockMvc.perform(get("/api/mua-vu")
                        .header("Authorization", "Bearer " + token2))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode listJson = objectMapper.readTree(listResult.getResponse().getContentAsString());
        for (JsonNode item : listJson) {
            assertThat(item.get("id").asText())
                    .withFailMessage("Tenant 2's MuaVu list contains Tenant 1's season: %s", item.get("id").asText())
                    .isNotEqualTo(tenant1MuaVu.getId().toString());
        }
    }

    @Test
    @DisplayName("Tier 2 - Cross-Tenant SoDaiLyKyGui: Tenant 2 cannot access Tenant 1's consignment partners")
    void testCrossTenantIsolationSoDaiLyKyGui() throws Exception {
        // Tenant 2 attempts GET Tenant 1's dealer by ID
        mockMvc.perform(get("/api/dai-ly-ky-gui/" + tenant1DaiLy.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to view Tenant 1's dealer!")
                        .isIn(403, 404));

        // Tenant 2 attempts DELETE Tenant 1's dealer
        mockMvc.perform(delete("/api/dai-ly-ky-gui/" + tenant1DaiLy.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to delete Tenant 1's dealer!")
                        .isIn(403, 404));

        // Tenant 2 GET all dealers -> must not contain Tenant 1's dealer
        MvcResult listResult = mockMvc.perform(get("/api/dai-ly-ky-gui")
                        .header("Authorization", "Bearer " + token2))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode listJson = objectMapper.readTree(listResult.getResponse().getContentAsString());
        for (JsonNode item : listJson) {
            assertThat(item.get("id").asText())
                    .withFailMessage("Tenant 2's dealer list leaked Tenant 1's dealer")
                    .isNotEqualTo(tenant1DaiLy.getId().toString());
        }
    }

    @Test
    @DisplayName("Tier 2 - Cross-Tenant KhoanUngTruoc: Tenant 2 cannot access Tenant 1's advance loans")
    void testCrossTenantIsolationKhoanUngTruoc() throws Exception {
        mockMvc.perform(get("/api/khoan-ung-truoc/" + tenant1KhoanUng.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to view Tenant 1's loan advance!")
                        .isIn(403, 404));

        mockMvc.perform(delete("/api/khoan-ung-truoc/" + tenant1KhoanUng.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to delete Tenant 1's loan advance!")
                        .isIn(403, 404));
    }

    @Test
    @DisplayName("Tier 2 - Cross-Tenant PhieuCanTruDotap: Tenant 2 cannot access Tenant 1's weighing slips")
    void testCrossTenantIsolationPhieuCanTruDotap() throws Exception {
        mockMvc.perform(get("/api/phieu-can-tru-dotap/" + tenant1PhieuCan.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to view Tenant 1's weighing slip!")
                        .isIn(403, 404));

        mockMvc.perform(delete("/api/phieu-can-tru-dotap/" + tenant1PhieuCan.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to delete Tenant 1's weighing slip!")
                        .isIn(403, 404));
    }

    @Test
    @DisplayName("Tier 2 - Cross-Tenant BangQuyetToanVu: Tenant 2 cannot view Tenant 1's season final settlement")
    void testCrossTenantIsolationBangQuyetToanVu() throws Exception {
        mockMvc.perform(get("/api/bang-quyet-toan-vu/" + tenant1BangQuyetToan.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to view Tenant 1's season settlement!")
                        .isIn(403, 404));
    }

    @Test
    @DisplayName("Tier 2 - Cross-Tenant FarmSnapshot: Tenant 2 cannot download or overwrite Tenant 1's snapshot")
    void testCrossTenantIsolationFarmSnapshot() throws Exception {
        // Tenant 2 attempts GET Tenant 1's snapshot
        mockMvc.perform(get("/api/nong-ho/" + tenant1.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to download Tenant 1's farm snapshot!")
                        .isIn(403, 404));

        // Tenant 2 attempts POST to overwrite Tenant 1's snapshot
        mockMvc.perform(post("/api/nong-ho/" + tenant1.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + token2)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"hijacked\":true}"))
                .andExpect(result -> assertThat(result.getResponse().getStatus())
                        .withFailMessage("Tenant 2 was able to overwrite Tenant 1's farm snapshot!")
                        .isIn(403, 404));
    }

    // ==========================================
    // Tier 3 - Cross-Feature Combinations
    // ==========================================

    @Test
    @DisplayName("Tier 3 - Tenant 1 authorized access succeeds while Tenant 2 is simultaneously rejected")
    void testDualTenantSymmetricAccessVerification() throws Exception {
        // Tenant 1 can access own MuaVu
        mockMvc.perform(get("/api/mua-vu/" + tenant1MuaVu.getId())
                        .header("Authorization", "Bearer " + token1))
                .andExpect(status().isOk());

        // Tenant 2 is rejected for same MuaVu
        mockMvc.perform(get("/api/mua-vu/" + tenant1MuaVu.getId())
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus()).isIn(403, 404));

        // Tenant 1 can access own snapshot
        mockMvc.perform(get("/api/nong-ho/" + tenant1.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + token1))
                .andExpect(status().isOk());

        // Tenant 2 is rejected for Tenant 1's snapshot
        mockMvc.perform(get("/api/nong-ho/" + tenant1.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + token2))
                .andExpect(result -> assertThat(result.getResponse().getStatus()).isIn(403, 404));
    }
}
