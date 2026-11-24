package com.caphe.e2e;

import com.caphe.entity.NongHo;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NhatKyChiPhiRepository;
import com.caphe.repository.NongHoRepository;
import com.caphe.service.JwtService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.Filter;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * E2E tests verifying Farm Sync API (GET & POST /api/nong-ho/{farmId}/snapshot)
 * backed by relational tables NONGHO, MUAVU, and NHATKYCHIPHI.
 */
@SpringBootTest
@Transactional
public class FarmSnapshotE2ETest {

    @Autowired
    private WebApplicationContext webApplicationContext;

    @Autowired
    private NongHoRepository nongHoRepository;

    @Autowired
    private MuaVuRepository muaVuRepository;

    @Autowired
    private NhatKyChiPhiRepository nhatKyChiPhiRepository;

    @Autowired
    private JwtService jwtService;

    private final ObjectMapper objectMapper = new ObjectMapper().findAndRegisterModules();

    private MockMvc mockMvc;
    private NongHo testFarmer;
    private String jwtToken;

    @BeforeEach
    void setUp() {
        Filter securityFilter = webApplicationContext.getBean("springSecurityFilterChain", Filter.class);
        mockMvc = MockMvcBuilders.webAppContextSetup(webApplicationContext)
                .addFilters(securityFilter)
                .build();

        testFarmer = nongHoRepository.save(NongHo.builder()
                .soDienThoai("+84908" + (int) (Math.random() * 900000 + 100000))
                .build());
        jwtToken = jwtService.generateToken(testFarmer);
    }

    @Test
    @DisplayName("Tier 1: POST snapshot persists relational tables and GET restores structured JSON")
    void testUploadAndRetrieveSnapshotRoundTrip() throws Exception {
        String farmId = testFarmer.getId().toString();
        String snapshotPayload = """
            {
              "farmer": "Nông hộ Nguyễn Văn Minh",
              "garden": "Vườn Cà Phê Cư M'gar",
              "seasonId": "vu-2026",
              "currentStage": 0,
              "phoiSayConfirmed": false,
              "seasons": [
                {
                  "id": "vu-2026",
                  "ten": "Mùa vụ 2026–2027",
                  "nam": 2026,
                  "trangThai": "Đang canh tác",
                  "mucTieuTuoiKg": 12000
                }
              ],
              "expenses": [
                {
                  "id": "cp-1",
                  "vuId": "vu-2026",
                  "loai": "Phân bón",
                  "giaiDoan": "Bón phân lần 1",
                  "ngay": "2026-10-18",
                  "soLuong": 500,
                  "donGia": 25000,
                  "donVi": "kg",
                  "ghiChu": "Phân bón NPK Đắk Lắk"
                }
              ],
              "harvests": [],
              "prices": []
            }
            """;

        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(snapshotPayload))
                .andExpect(status().isOk());

        MvcResult getResult = mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode downloadedNode = objectMapper.readTree(getResult.getResponse().getContentAsString());
        assertThat(downloadedNode.get("farmer").asText()).isEqualTo("Nông hộ Nguyễn Văn Minh");
        assertThat(downloadedNode.get("garden").asText()).isEqualTo("Vườn Cà Phê Cư M'gar");
        assertThat(downloadedNode.get("seasons").size()).isEqualTo(1);
        assertThat(downloadedNode.get("seasons").get(0).get("ten").asText()).isEqualTo("Mùa vụ 2026–2027");
        assertThat(downloadedNode.get("expenses").size()).isEqualTo(1);
        assertThat(downloadedNode.get("expenses").get(0).get("loai").asText()).isEqualTo("Phân bón");
        assertThat(downloadedNode.get("expenses").get(0).get("soLuong").asDouble()).isEqualTo(500.0);
        assertThat(downloadedNode.get("expenses").get(0).get("ghiChu").asText()).isEqualTo("Phân bón NPK Đắk Lắk");

        assertThat(muaVuRepository.findByNongHoId(testFarmer.getId())).hasSize(1);
        assertThat(nhatKyChiPhiRepository.findByMuaVuNongHoId(testFarmer.getId())).hasSize(1);
    }

    @Test
    @DisplayName("Tier 2: Fresh account without seasons/expenses returns 204 No Content")
    void testGetNonExistentSnapshotReturnsNoContent() throws Exception {
        mockMvc.perform(get("/api/nong-ho/" + testFarmer.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(result -> {
                    int status = result.getResponse().getStatus();
                    assertThat(status).isIn(204, 404);
                });
    }

    @Test
    @DisplayName("Tier 2: Overwriting snapshot updates relational records without duplication")
    void testOverwriteSnapshotUpdatesPayload() throws Exception {
        String farmId = testFarmer.getId().toString();

        String version1 = """
            {
              "farmer": "Văn A",
              "garden": "Vườn A",
              "seasons": [{"id": "mv-2026", "ten": "Vụ 2026–2027", "nam": 2026, "trangThai": "Đang canh tác"}],
              "expenses": [
                {"id": "cp-old", "vuId": "mv-2026", "loai": "Tưới nước", "giaiDoan": "Tưới nước", "ngay": "2026-08-01", "soLuong": 1, "donGia": 500000, "donVi": "lần", "ghiChu": "Cũ"}
              ]
            }
            """;
        String version2 = """
            {
              "farmer": "Văn A",
              "garden": "Vườn B",
              "seasons": [{"id": "mv-2026", "ten": "Vụ 2026–2027", "nam": 2026, "trangThai": "Đang thu hoạch"}],
              "expenses": [
                {"id": "cp-new", "vuId": "mv-2026", "loai": "Phân bón", "giaiDoan": "Bón phân lần 1", "ngay": "2026-09-01", "soLuong": 2, "donGia": 400000, "donVi": "bao", "ghiChu": "Mới"}
              ]
            }
            """;

        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(version1))
                .andExpect(status().isOk());

        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(version2))
                .andExpect(status().isOk());

        MvcResult result = mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode responseNode = objectMapper.readTree(result.getResponse().getContentAsString());
        assertThat(responseNode.get("garden").asText()).isEqualTo("Vườn B");
        assertThat(responseNode.get("seasons")).hasSize(1);
        assertThat(responseNode.get("seasons").get(0).get("trangThai").asText()).isEqualTo("Đang thu hoạch");
        assertThat(responseNode.get("expenses")).hasSize(1);
        assertThat(responseNode.get("expenses").get(0).get("loai").asText()).isEqualTo("Phân bón");
        assertThat(muaVuRepository.findByNongHoId(testFarmer.getId())).hasSize(1);
        assertThat(nhatKyChiPhiRepository.findByMuaVuNongHoId(testFarmer.getId())).hasSize(1);
    }

    @Test
    @DisplayName("Tier 2: Large expense payload (150 entries) persists and restores cleanly")
    void testLargePayloadSnapshotHandling() throws Exception {
        String farmId = testFarmer.getId().toString();

        StringBuilder sb = new StringBuilder();
        sb.append("{\"farmer\":\"Nông hộ Lớn\",\"garden\":\"Vườn Lớn\",\"seasons\":[{\"id\":\"mv-2026\",\"ten\":\"Vụ 2026–2027\",\"nam\":2026}],\"expenses\":[");
        for (int i = 0; i < 150; i++) {
            if (i > 0) sb.append(",");
            sb.append(String.format(
                    "{\"id\":\"cp-%d\",\"vuId\":\"mv-2026\",\"loai\":\"Phân bón\",\"giaiDoan\":\"Bón phân lần 1\",\"ngay\":\"2026-11-%02d\",\"soLuong\":10,\"donGia\":%d,\"donVi\":\"kg\",\"ghiChu\":\"Mục %d\"}",
                    i, (i % 28) + 1, 10000 + i, i));
        }
        sb.append("]}");

        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(sb.toString()))
                .andExpect(status().isOk());

        MvcResult result = mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode root = objectMapper.readTree(result.getResponse().getContentAsString());
        assertThat(root.get("expenses").size()).isEqualTo(150);
    }

    @Test
    @DisplayName("Tier 2: Vietnamese UTF-8 characters preserved accurately")
    void testVietnameseUtf8PayloadPreservation() throws Exception {
        String farmId = testFarmer.getId().toString();
        String unicodePayload = """
            {
              "farmer": "Lê Văn H'Hen Niê",
              "garden": "Đắk Lắk - Buôn Ma Thuột",
              "seasons": [{"id": "mv-2026", "ten": "Vụ 2026–2027", "nam": 2026}],
              "expenses": [
                {
                  "id": "cp-utf8",
                  "vuId": "mv-2026",
                  "loai": "Vật tư khác",
                  "giaiDoan": "Tưới nước",
                  "ngay": "2026-10-01",
                  "soLuong": 2,
                  "donGia": 150000,
                  "donVi": "lít",
                  "ghiChu": "Cà phê Robusta sẻ đặc sản ☕🌱"
                }
              ]
            }
            """;

        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON_VALUE + ";charset=UTF-8")
                        .content(unicodePayload))
                .andExpect(status().isOk());

        MvcResult result = mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        String responseBody = result.getResponse().getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
        JsonNode node = objectMapper.readTree(responseBody);
        assertThat(node.get("farmer").asText()).isEqualTo("Lê Văn H'Hen Niê");
        assertThat(node.get("garden").asText()).isEqualTo("Đắk Lắk - Buôn Ma Thuột");
        assertThat(node.get("expenses").get(0).get("ghiChu").asText()).contains("☕🌱");
    }

    @Test
    @DisplayName("Tier 2: Unauthenticated snapshot requests rejected with 401 or 403")
    void testUnauthenticatedSnapshotAccessRejected() throws Exception {
        String farmId = UUID.randomUUID().toString();

        mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot"))
                .andExpect(result -> assertThat(result.getResponse().getStatus()).isIn(401, 403));

        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"unauth\":true}"))
                .andExpect(result -> assertThat(result.getResponse().getStatus()).isIn(401, 403));
    }

    @Test
    @DisplayName("Tier 3: Multi-farm snapshots maintain distinct isolated storage")
    void testMultiFarmSnapshotIsolation() throws Exception {
        NongHo farmerA = nongHoRepository.save(NongHo.builder().soDienThoai("+84901000011").build());
        NongHo farmerB = nongHoRepository.save(NongHo.builder().soDienThoai("+84901000022").build());
        String tokenA = jwtService.generateToken(farmerA);
        String tokenB = jwtService.generateToken(farmerB);

        String payloadA = "{\"farmer\":\"Nông hộ A\",\"garden\":\"Vườn ALPHA\",\"seasons\":[{\"id\":\"s1\",\"ten\":\"Vụ A\",\"nam\":2026}]}";
        String payloadB = "{\"farmer\":\"Nông hộ B\",\"garden\":\"Vườn BETA\",\"seasons\":[{\"id\":\"s2\",\"ten\":\"Vụ B\",\"nam\":2026}]}";

        mockMvc.perform(post("/api/nong-ho/" + farmerA.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(payloadA))
                .andExpect(status().isOk());

        mockMvc.perform(post("/api/nong-ho/" + farmerB.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + tokenB)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(payloadB))
                .andExpect(status().isOk());

        MvcResult resA = mockMvc.perform(get("/api/nong-ho/" + farmerA.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + tokenA))
                .andExpect(status().isOk()).andReturn();
        assertThat(objectMapper.readTree(resA.getResponse().getContentAsString()).get("garden").asText())
                .isEqualTo("Vườn ALPHA");

        MvcResult resB = mockMvc.perform(get("/api/nong-ho/" + farmerB.getId() + "/snapshot")
                        .header("Authorization", "Bearer " + tokenB))
                .andExpect(status().isOk()).andReturn();
        assertThat(objectMapper.readTree(resB.getResponse().getContentAsString()).get("garden").asText())
                .isEqualTo("Vườn BETA");
    }

    @Test
    @DisplayName("Tier 4: Real-world sync cycle: initial backup -> offline expense update -> restore")
    void testRealWorldMobileAppStoreSyncLifecycle() throws Exception {
        String farmId = testFarmer.getId().toString();

        String mobileInitialState = """
            {
              "farmer": "Nguyễn Văn Minh",
              "garden": "Đồi Cà Phê 1",
              "seasonId": "vu-2026",
              "currentStage": 0,
              "seasons": [{"id": "vu-2026", "ten": "Vụ 2026–2027", "nam": 2026}],
              "expenses": []
            }
            """;
        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(mobileInitialState))
                .andExpect(status().isOk());

        String mobileUpdatedState = """
            {
              "farmer": "Nguyễn Văn Minh",
              "garden": "Đồi Cà Phê 1",
              "seasonId": "vu-2026",
              "currentStage": 0,
              "seasons": [{"id": "vu-2026", "ten": "Vụ 2026–2027", "nam": 2026}],
              "expenses": [
                {
                  "id": "cp-1",
                  "vuId": "vu-2026",
                  "loai": "Nhân công",
                  "giaiDoan": "Thu hoạch",
                  "ngay": "2026-11-12",
                  "soLuong": 1,
                  "donGia": 8500000,
                  "donVi": "lần",
                  "ghiChu": "Tiền thuê nhân công hái"
                }
              ]
            }
            """;
        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(mobileUpdatedState))
                .andExpect(status().isOk());

        MvcResult restored = mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode restoredNode = objectMapper.readTree(restored.getResponse().getContentAsString());
        assertThat(restoredNode.get("farmer").asText()).isEqualTo("Nguyễn Văn Minh");
        assertThat(restoredNode.get("expenses")).hasSize(1);
        assertThat(restoredNode.get("expenses").get(0).get("ghiChu").asText())
                .isEqualTo("Tiền thuê nhân công hái");
        assertThat(restoredNode.get("expenses").get(0).get("donGia").asDouble()).isEqualTo(8500000.0);
    }
}
