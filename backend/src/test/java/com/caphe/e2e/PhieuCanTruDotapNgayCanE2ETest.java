package com.caphe.e2e;

import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import com.caphe.entity.MuaVu;
import com.caphe.entity.NongHo;
import com.caphe.entity.PhieuCanTruDotap;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NongHoRepository;
import com.caphe.repository.PhieuCanTruDotapRepository;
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
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * E2E tests verifying R4.2 PhieuCanTruDotap `LocalDate ngayCan` field
 * Covers presence, persistence, and serialization across entity, Request/Response DTOs, and REST API.
 */
@SpringBootTest
public class PhieuCanTruDotapNgayCanE2ETest {

    @Autowired
    private WebApplicationContext webApplicationContext;

    @Autowired
    private NongHoRepository nongHoRepository;

    @Autowired
    private MuaVuRepository muaVuRepository;

    @Autowired
    private DaiLyKyGuiRepository daiLyKyGuiRepository;

    @Autowired
    private PhieuCanTruDotapRepository phieuCanTruDotapRepository;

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
    private NongHo farmer;
    private MuaVu season;
    private SoDaiLyKyGui dealer;
    private String jwtToken;

    @BeforeEach
    void setUp() {
        Filter securityFilter = webApplicationContext.getBean("springSecurityFilterChain", Filter.class);
        mockMvc = MockMvcBuilders.webAppContextSetup(webApplicationContext)
                .addFilters(securityFilter)
                .build();

        phieuCanTruDotapRepository.deleteAll();

        if (nongHoRepository.count() == 0) {
            farmer = nongHoRepository.save(NongHo.builder()
                    .hoTen("Nông hộ Cà Phê E2E")
                    .soDienThoai("0912345678")
                    .khuVuc("Đắk Lắk")
                    .build());
        } else {
            farmer = nongHoRepository.findAll().get(0);
        }

        jwtToken = jwtService.generateToken(farmer);

        season = muaVuRepository.save(MuaVu.builder()
                .nongHo(farmer)
                .tenMuaVu("Mùa vụ Thu Hoạch 2026")
                .namCanhTac(2026)
                .trangThai("Đang thu hoạch")
                .build());

        dealer = daiLyKyGuiRepository.save(SoDaiLyKyGui.builder()
                .nongHo(farmer)
                .tenDaiLy("Đại lý Cà Phê Hòa Thắng")
                .soDienThoai("0978111222")
                .trangThaiSo("Đang hoạt động")
                .build());
    }

    // ==========================================
    // Tier 1 - Feature Coverage
    // ==========================================

    @Test
    @DisplayName("Tier 1 - R4.2: Entity and DTO reflection contracts guarantee LocalDate ngayCan exists")
    void testReflectionContractForNgayCanField() throws Exception {
        // 1. PhieuCanTruDotap Entity field check
        Field entityField = PhieuCanTruDotap.class.getDeclaredField("ngayCan");
        assertThat(entityField.getType()).isEqualTo(LocalDate.class);

        // 2. PhieuCanTruDotapRequest accessor check
        Method requestMethod = PhieuCanTruDotapRequest.class.getMethod("ngayCan");
        assertThat(requestMethod.getReturnType()).isEqualTo(LocalDate.class);

        // 3. PhieuCanTruDotapResponse accessor check
        Method responseMethod = PhieuCanTruDotapResponse.class.getMethod("ngayCan");
        assertThat(responseMethod.getReturnType()).isEqualTo(LocalDate.class);
    }

    @Test
    @DisplayName("Tier 1 - R4.2: POST /api/phieu-can-tru-dotap with ngayCan persists and serializes correctly")
    void testCreatePhieuCanTruDotapWithNgayCan() throws Exception {
        LocalDate harvestDate = LocalDate.of(2026, 11, 14);

        PhieuCanTruDotapRequest request = new PhieuCanTruDotapRequest(
                BigDecimal.valueOf(1500.0),
                BigDecimal.valueOf(15.0),
                BigDecimal.valueOf(25),
                BigDecimal.valueOf(0.5),
                BigDecimal.valueOf(1485.0),
                BigDecimal.valueOf(15.0),
                BigDecimal.valueOf(1.0),
                BigDecimal.valueOf(20.0),
                BigDecimal.valueOf(0.0),
                BigDecimal.valueOf(20.0),
                BigDecimal.valueOf(1465.0),
                BigDecimal.valueOf(110000.0),
                BigDecimal.valueOf(161150000.0),
                "Cà phê nhân tươi",
                harvestDate,
                season.getId(),
                dealer.getId()
        );

        MvcResult postResult = mockMvc.perform(post("/api/phieu-can-tru-dotap")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andReturn();

        String postBody = postResult.getResponse().getContentAsString();
        JsonNode postJson = objectMapper.readTree(postBody);
        UUID createdId = UUID.fromString(postJson.get("id").asText());

        assertThat(postJson.has("ngayCan")).isTrue();
        assertThat(postJson.get("ngayCan").asText()).isEqualTo("2026-11-14");

        // Verify direct database persistence
        PhieuCanTruDotap persisted = phieuCanTruDotapRepository.findById(createdId).orElseThrow();
        assertThat(persisted.getNgayCan()).isEqualTo(harvestDate);

        // Verify GET /api/phieu-can-tru-dotap/{id} returns ngayCan
        MvcResult getResult = mockMvc.perform(get("/api/phieu-can-tru-dotap/" + createdId)
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode getJson = objectMapper.readTree(getResult.getResponse().getContentAsString());
        assertThat(getJson.get("ngayCan").asText()).isEqualTo("2026-11-14");
    }

    // ==========================================
    // Tier 2 - Boundary & Corner Cases
    // ==========================================

    @Test
    @DisplayName("Tier 2 - Boundary dates: past date, leap day, and future date handled accurately")
    void testBoundaryDatesPersistence() throws Exception {
        LocalDate[] boundaryDates = new LocalDate[]{
                LocalDate.of(1995, 5, 20),   // Past historical date
                LocalDate.of(2024, 2, 29),   // Leap day
                LocalDate.of(2035, 12, 31)   // Far future date
        };

        for (LocalDate testDate : boundaryDates) {
            PhieuCanTruDotapRequest req = new PhieuCanTruDotapRequest(
                    BigDecimal.valueOf(1000.0), null, null, null, null,
                    null, null, null, null, null,
                    BigDecimal.valueOf(980.0), BigDecimal.valueOf(100000.0),
                    BigDecimal.valueOf(98000000.0), "Cà nhân",
                    testDate, season.getId(), dealer.getId()
            );

            MvcResult res = mockMvc.perform(post("/api/phieu-can-tru-dotap")
                            .header("Authorization", "Bearer " + jwtToken)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(objectMapper.writeValueAsString(req)))
                    .andExpect(status().isCreated())
                    .andReturn();

            JsonNode json = objectMapper.readTree(res.getResponse().getContentAsString());
            assertThat(json.get("ngayCan").asText()).isEqualTo(testDate.toString());

            UUID id = UUID.fromString(json.get("id").asText());
            PhieuCanTruDotap saved = phieuCanTruDotapRepository.findById(id).orElseThrow();
            assertThat(saved.getNgayCan()).isEqualTo(testDate);
        }
    }

    @Test
    @DisplayName("Tier 2 - Null ngayCan in request defaults gracefully without throwing 500 error")
    void testNullNgayCanDefaultsGracefully() throws Exception {
        PhieuCanTruDotapRequest req = new PhieuCanTruDotapRequest(
                BigDecimal.valueOf(800.0), null, null, null, null,
                null, null, null, null, null,
                BigDecimal.valueOf(780.0), BigDecimal.valueOf(105000.0),
                BigDecimal.valueOf(81900000.0), "Cà tươi",
                null, // Explicitly null
                season.getId(), dealer.getId()
        );

        MvcResult res = mockMvc.perform(post("/api/phieu-can-tru-dotap")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isCreated())
                .andReturn();

        JsonNode json = objectMapper.readTree(res.getResponse().getContentAsString());
        assertThat(json.has("ngayCan")).isTrue();
        assertThat(json.get("ngayCan").isNull()).isFalse();

        // Must default to today
        assertThat(json.get("ngayCan").asText()).isEqualTo(LocalDate.now().toString());
    }

    @Test
    @DisplayName("Tier 2 - PUT /api/phieu-can-tru-dotap/{id} modifies existing ngayCan successfully")
    void testUpdateNgayCanViaPutEndpoint() throws Exception {
        // Initial creation with date 2026-11-01
        PhieuCanTruDotap initial = phieuCanTruDotapRepository.save(PhieuCanTruDotap.builder()
                .muaVu(season)
                .daiLy(dealer)
                .tongSoCanKg(BigDecimal.valueOf(1200))
                .khoiLuongThucNhanKg(BigDecimal.valueOf(1180))
                .thanhTien(BigDecimal.valueOf(120000000))
                .loaiXuLy("Cà nhân")
                .ngayCan(LocalDate.of(2026, 11, 1))
                .build());

        LocalDate updatedDate = LocalDate.of(2026, 11, 15);
        PhieuCanTruDotapRequest updateReq = new PhieuCanTruDotapRequest(
                BigDecimal.valueOf(1200.0), null, null, null, null,
                null, null, null, null, null,
                BigDecimal.valueOf(1180.0), BigDecimal.valueOf(100000.0),
                BigDecimal.valueOf(120000000.0), "Cà nhân đã hiệu chỉnh",
                updatedDate, season.getId(), dealer.getId()
        );

        MvcResult putResult = mockMvc.perform(put("/api/phieu-can-tru-dotap/" + initial.getId())
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(updateReq)))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode putJson = objectMapper.readTree(putResult.getResponse().getContentAsString());
        assertThat(putJson.get("ngayCan").asText()).isEqualTo("2026-11-15");

        PhieuCanTruDotap updated = phieuCanTruDotapRepository.findById(initial.getId()).orElseThrow();
        assertThat(updated.getNgayCan()).isEqualTo(updatedDate);
    }

    // ==========================================
    // Tier 3 - Cross-Feature Combinations
    // ==========================================

    @Test
    @DisplayName("Tier 3 - GET /api/phieu-can-tru-dotap includes valid ngayCan across multiple tickets")
    void testGetAllWeighingTicketsIncludesNgayCan() throws Exception {
        phieuCanTruDotapRepository.save(PhieuCanTruDotap.builder()
                .muaVu(season).daiLy(dealer).ngayCan(LocalDate.of(2026, 11, 10))
                .tongSoCanKg(BigDecimal.valueOf(1000)).build());

        phieuCanTruDotapRepository.save(PhieuCanTruDotap.builder()
                .muaVu(season).daiLy(dealer).ngayCan(LocalDate.of(2026, 11, 11))
                .tongSoCanKg(BigDecimal.valueOf(2000)).build());

        MvcResult listResult = mockMvc.perform(get("/api/phieu-can-tru-dotap")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode listJson = objectMapper.readTree(listResult.getResponse().getContentAsString());
        assertThat(listJson.isArray()).isTrue();
        assertThat(listJson.size()).isGreaterThanOrEqualTo(2);

        for (JsonNode item : listJson) {
            assertThat(item.has("ngayCan")).isTrue();
            assertThat(item.get("ngayCan").asText()).matches("^\\d{4}-\\d{2}-\\d{2}$");
        }
    }

    // ==========================================
    // Tier 4 - Real-World Application Scenarios
    // ==========================================

    @Test
    @DisplayName("Tier 4 - Real-world harvest sequence: 3 consecutive harvest days recorded with accurate weighing dates")
    void testRealWorldHarvestChronology() throws Exception {
        LocalDate[] harvestSchedule = new LocalDate[]{
                LocalDate.of(2026, 11, 10),
                LocalDate.of(2026, 11, 11),
                LocalDate.of(2026, 11, 12)
        };

        for (int i = 0; i < harvestSchedule.length; i++) {
            LocalDate date = harvestSchedule[i];
            BigDecimal grossWeight = BigDecimal.valueOf(2000 + i * 500);
            BigDecimal netWeight = grossWeight.subtract(BigDecimal.valueOf(40));
            BigDecimal unitPrice = BigDecimal.valueOf(112000);
            BigDecimal totalAmount = netWeight.multiply(unitPrice);

            PhieuCanTruDotapRequest req = new PhieuCanTruDotapRequest(
                    grossWeight, BigDecimal.valueOf(20), BigDecimal.valueOf(40),
                    BigDecimal.valueOf(0.5), grossWeight.subtract(BigDecimal.valueOf(20)),
                    BigDecimal.valueOf(15.0), BigDecimal.valueOf(0.8), BigDecimal.valueOf(20),
                    BigDecimal.ZERO, BigDecimal.valueOf(20), netWeight,
                    unitPrice, totalAmount, "Robusta thu hoạch đợt " + (i + 1),
                    date, season.getId(), dealer.getId()
            );

            MvcResult result = mockMvc.perform(post("/api/phieu-can-tru-dotap")
                            .header("Authorization", "Bearer " + jwtToken)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(objectMapper.writeValueAsString(req)))
                    .andExpect(status().isCreated())
                    .andReturn();

            JsonNode node = objectMapper.readTree(result.getResponse().getContentAsString());
            assertThat(node.get("ngayCan").asText()).isEqualTo(date.toString());
            assertThat(node.get("khoiLuongThucNhanKg").asDouble()).isEqualTo(netWeight.doubleValue());
        }

        // Verify total records in DB
        assertThat(phieuCanTruDotapRepository.count()).isEqualTo(3);
    }
}
