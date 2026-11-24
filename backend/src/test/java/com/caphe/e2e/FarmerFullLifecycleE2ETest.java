package com.caphe.e2e;

import com.caphe.dto.*;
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
import java.time.LocalDate;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * E2E tests verifying Tier 4 Real-World Application Scenarios:
 * Full coffee farmer lifecycle from season setup, partner consignment, advance loans,
 * weighing slips with explicit ngayCan, price fixation, and snapshot cloud synchronization.
 */
@SpringBootTest
public class FarmerFullLifecycleE2ETest {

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
    private NongHo farmerA;
    private String tokenA;

    @BeforeEach
    void setUp() {
        Filter securityFilter = webApplicationContext.getBean("springSecurityFilterChain", Filter.class);
        mockMvc = MockMvcBuilders.webAppContextSetup(webApplicationContext)
                .addFilters(securityFilter)
                .build();

        bangQuyetToanVuRepository.deleteAll();
        phieuChotGiaRepository.deleteAll();
        phieuCanTruDotapRepository.deleteAll();
        khoanUngTruocRepository.deleteAll();
        daiLyKyGuiRepository.deleteAll();
        muaVuRepository.deleteAll();

        farmerA = nongHoRepository.findBySoDienThoai("0919999888").orElseGet(() ->
                nongHoRepository.save(NongHo.builder()
                        .hoTen("Nông hộ Cà Phê Đắk Lắk Chuẩn")
                        .soDienThoai("0919999888")
                        .khuVuc("Cư M'gar, Đắk Lắk")
                        .build()));

        tokenA = jwtService.generateToken(farmerA);
    }

    @Test
    @DisplayName("Tier 4 - Scenario 1: Complete Farmer Harvest, Consignment, Weighing, Price Fixation, and Cloud Sync Lifecycle")
    void testCompleteFarmerLifecycle() throws Exception {
        // -------------------------------------------------------------
        // Step 1: Farmer establishes new crop season (MuaVu)
        // -------------------------------------------------------------
        MuaVuRequest seasonReq = new MuaVuRequest(
                "Mùa Vụ Robusta Đắk Lắk 2026-2027",
                2026,
                BigDecimal.valueOf(15000), // 15,000 kg cà tươi dự kiến
                BigDecimal.valueOf(3200),  // 3,200 kg cà nhân dự kiến
                BigDecimal.valueOf(4.5),   // tỷ lệ hao hụt 4.5%
                BigDecimal.valueOf(48000), // giá vốn hòa vốn 48k/kg
                BigDecimal.ZERO,
                "Đang thu hoạch",
                farmerA.getId()
        );

        MvcResult seasonResult = mockMvc.perform(post("/api/mua-vu")
                        .header("Authorization", "Bearer " + tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(seasonReq)))
                .andExpect(status().isCreated())
                .andReturn();

        JsonNode seasonJson = objectMapper.readTree(seasonResult.getResponse().getContentAsString());
        UUID seasonId = UUID.fromString(seasonJson.get("id").asText());
        assertThat(seasonJson.get("tenMuaVu").asText()).isEqualTo("Mùa Vụ Robusta Đắk Lắk 2026-2027");

        // -------------------------------------------------------------
        // Step 2: Farmer registers a consignment dealer (SoDaiLyKyGui)
        // -------------------------------------------------------------
        DaiLyKyGuiRequest dealerReq = new DaiLyKyGuiRequest(
                "Đại lý Nông sản Thắng Lợi Cư M'gar",
                "0978888999",
                BigDecimal.ZERO,
                "Đang hoạt động",
                farmerA.getId()
        );

        MvcResult dealerResult = mockMvc.perform(post("/api/dai-ly-ky-gui")
                        .header("Authorization", "Bearer " + tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dealerReq)))
                .andExpect(status().isCreated())
                .andReturn();

        JsonNode dealerJson = objectMapper.readTree(dealerResult.getResponse().getContentAsString());
        UUID dealerId = UUID.fromString(dealerJson.get("id").asText());
        assertThat(dealerJson.get("tenDaiLy").asText()).isEqualTo("Đại lý Nông sản Thắng Lợi Cư M'gar");

        // -------------------------------------------------------------
        // Step 3: Farmer takes a cash advance (KhoanUngTruoc) for fertilizer
        // -------------------------------------------------------------
        KhoanUngTruocRequest loanReq = new KhoanUngTruocRequest(
                "Tạm ứng tiền mặt mua phân bón đợt 1",
                BigDecimal.valueOf(50000000), // 50,000,000 VND
                BigDecimal.valueOf(0.8),      // 0.8%/tháng
                LocalDate.of(2026, 9, 15),
                BigDecimal.valueOf(50000000),
                false,
                dealerId
        );

        MvcResult loanResult = mockMvc.perform(post("/api/khoan-ung-truoc")
                        .header("Authorization", "Bearer " + tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(loanReq)))
                .andExpect(status().isCreated())
                .andReturn();

        JsonNode loanJson = objectMapper.readTree(loanResult.getResponse().getContentAsString());
        assertThat(loanJson.get("soTienGoc").asDouble()).isEqualTo(50000000.0);

        // -------------------------------------------------------------
        // Step 4: Harvest Batch 1 weighing ticket with explicit ngayCan
        // -------------------------------------------------------------
        LocalDate harvestDate1 = LocalDate.of(2026, 11, 10);
        PhieuCanTruDotapRequest ticket1Req = new PhieuCanTruDotapRequest(
                BigDecimal.valueOf(2500.0), // Tổng cân 2500 kg
                BigDecimal.valueOf(25.0),   // Trừ bì
                BigDecimal.valueOf(50),     // 50 bao
                BigDecimal.valueOf(0.5),    // 0.5 kg/vỏ
                BigDecimal.valueOf(2475.0), // Khối lượng tịnh
                BigDecimal.valueOf(15.2),   // Độ ẩm 15.2%
                BigDecimal.valueOf(1.0),    // Độ tạp 1.0%
                BigDecimal.valueOf(30.0),   // Trừ chuẩn bao
                BigDecimal.ZERO,
                BigDecimal.valueOf(30.0),   // Số ký trừ thực tế
                BigDecimal.valueOf(2445.0), // Khối lượng thực nhận
                BigDecimal.valueOf(112000), // Đơn giá giao dịch 112,000 VND/kg
                BigDecimal.valueOf(273840000),
                "Cà phê nhân xô",
                harvestDate1,               // R4.2 ngayCan
                seasonId,
                dealerId
        );

        MvcResult ticket1Result = mockMvc.perform(post("/api/phieu-can-tru-dotap")
                        .header("Authorization", "Bearer " + tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(ticket1Req)))
                .andExpect(status().isCreated())
                .andReturn();

        JsonNode ticket1Json = objectMapper.readTree(ticket1Result.getResponse().getContentAsString());
        assertThat(ticket1Json.get("ngayCan").asText()).isEqualTo("2026-11-10");
        assertThat(ticket1Json.get("khoiLuongThucNhanKg").asDouble()).isEqualTo(2445.0);

        // -------------------------------------------------------------
        // Step 5: Harvest Batch 2 weighing ticket with subsequent ngayCan
        // -------------------------------------------------------------
        LocalDate harvestDate2 = LocalDate.of(2026, 11, 14);
        PhieuCanTruDotapRequest ticket2Req = new PhieuCanTruDotapRequest(
                BigDecimal.valueOf(1800.0),
                BigDecimal.valueOf(20.0),
                BigDecimal.valueOf(36),
                BigDecimal.valueOf(0.5),
                BigDecimal.valueOf(1780.0),
                BigDecimal.valueOf(14.8),
                BigDecimal.valueOf(0.8),
                BigDecimal.valueOf(25.0),
                BigDecimal.ZERO,
                BigDecimal.valueOf(25.0),
                BigDecimal.valueOf(1755.0),
                BigDecimal.valueOf(113000),
                BigDecimal.valueOf(198315000),
                "Cà phê nhân xô",
                harvestDate2,               // R4.2 ngayCan
                seasonId,
                dealerId
        );

        MvcResult ticket2Result = mockMvc.perform(post("/api/phieu-can-tru-dotap")
                        .header("Authorization", "Bearer " + tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(ticket2Req)))
                .andExpect(status().isCreated())
                .andReturn();

        JsonNode ticket2Json = objectMapper.readTree(ticket2Result.getResponse().getContentAsString());
        assertThat(ticket2Json.get("ngayCan").asText()).isEqualTo("2026-11-14");

        // -------------------------------------------------------------
        // Step 6: Farmer executes price fixing (PhieuChotGia)
        // -------------------------------------------------------------
        PhieuChotGiaRequest priceFixReq = new PhieuChotGiaRequest(
                BigDecimal.valueOf(3000),    // Chốt bán 3000 kg
                BigDecimal.valueOf(115000),  // Giá chốt 115,000 VND/kg
                BigDecimal.valueOf(345000000),// Tổng tiền bán 345,000,000 VND
                BigDecimal.valueOf(50000000), // Cấn trừ tiền gốc tạm ứng
                BigDecimal.valueOf(800000),   // Tiền lãi phát sinh
                BigDecimal.valueOf(294200000),// Tiền thực lĩnh
                LocalDate.of(2026, 11, 15),
                dealerId,
                seasonId
        );

        MvcResult priceFixResult = mockMvc.perform(post("/api/phieu-chot-gia")
                        .header("Authorization", "Bearer " + tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(priceFixReq)))
                .andExpect(status().isCreated())
                .andReturn();

        JsonNode priceFixJson = objectMapper.readTree(priceFixResult.getResponse().getContentAsString());
        assertThat(priceFixJson.get("donGiaDaiLyChot").asDouble()).isEqualTo(115000.0);

        // -------------------------------------------------------------
        // Step 7: Cloud snapshot backup of entire farmer state
        // -------------------------------------------------------------
        String fullSnapshotPayload = String.format("""
            {
              "farmer": "Nông hộ Cà Phê Đắk Lắk Chuẩn",
              "garden": "Cư M'gar, Đắk Lắk",
              "seasonId": "%s",
              "seasons": [
                {
                  "id": "%s",
                  "ten": "Mùa Vụ Robusta Đắk Lắk 2026-2027",
                  "nam": 2026,
                  "trangThai": "Đang thu hoạch",
                  "mucTieuTuoiKg": 15000
                }
              ],
              "expenses": [
                {
                  "id": "cp-e2e-1",
                  "vuId": "%s",
                  "loai": "Nhân công",
                  "giaiDoan": "Thu hoạch",
                  "ngay": "2026-11-12",
                  "soLuong": 10,
                  "donGia": 300000,
                  "donVi": "công",
                  "ghiChu": "Công hái đợt 1"
                }
              ]
            }
            """, seasonId, seasonId, seasonId);

        mockMvc.perform(post("/api/nong-ho/" + farmerA.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(fullSnapshotPayload))
                .andExpect(status().isOk());

        // -------------------------------------------------------------
        // Step 8: Verify snapshot retrieval integrity
        // -------------------------------------------------------------
        MvcResult getSnapshotResult = mockMvc.perform(get("/api/nong-ho/" + farmerA.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + tokenA))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode restoredSnapshot = objectMapper.readTree(getSnapshotResult.getResponse().getContentAsString());
        assertThat(restoredSnapshot.get("farmer").asText()).isEqualTo("Nông hộ Cà Phê Đắk Lắk Chuẩn");
        assertThat(restoredSnapshot.get("seasons").get(0).get("id").asText()).isEqualTo(seasonId.toString());
        assertThat(restoredSnapshot.get("expenses")).hasSize(1);
        assertThat(restoredSnapshot.get("expenses").get(0).get("ghiChu").asText()).isEqualTo("Công hái đợt 1");
    }
}
