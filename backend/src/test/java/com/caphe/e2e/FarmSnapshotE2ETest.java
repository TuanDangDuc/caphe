package com.caphe.e2e;

import com.caphe.entity.NongHo;
import com.caphe.repository.FarmSnapshotRepository;
import com.caphe.repository.NongHoRepository;
import com.caphe.service.JwtService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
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

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * E2E tests verifying R3.2 Backend Farm Snapshot API (GET & POST /api/nong-ho/{farmId}/snapshot)
 * Covers Tier 1 (Feature), Tier 2 (Boundaries), Tier 3 (Combinations), Tier 4 (Real-World Sync Lifecycle).
 */
@SpringBootTest
public class FarmSnapshotE2ETest {

    @Autowired
    private WebApplicationContext webApplicationContext;

    @Autowired
    private NongHoRepository nongHoRepository;

    @Autowired
    private FarmSnapshotRepository farmSnapshotRepository;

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

        farmSnapshotRepository.deleteAll();

        // Ensure at least one registered farmer exists for valid JWT authentication
        if (nongHoRepository.count() == 0) {
            testFarmer = nongHoRepository.save(NongHo.builder()
                    .hoTen("Nông hộ Thử Nghiệm Snapshot")
                    .soDienThoai("0987654321")
                    .khuVuc("Đắk Lắk")
                    .build());
        } else {
            testFarmer = nongHoRepository.findAll().get(0);
        }
        jwtToken = jwtService.generateToken(testFarmer);
    }

    // ==========================================
    // Tier 1 - Feature Coverage
    // ==========================================

    @Test
    @DisplayName("Tier 1 - R3.2: POST snapshot stores valid JSON payload and GET retrieves exact payload")
    void testUploadAndRetrieveSnapshotRoundTrip() throws Exception {
        String farmId = "farm-" + UUID.randomUUID();
        String snapshotPayload = """
            {
              "farmer": "Nông hộ Nguyễn Văn Minh",
              "garden": "Vườn Cà Phê Cư M'gar",
              "seasonId": "vu-2026",
              "currentStage": 1,
              "phoiSayConfirmed": true,
              "seasons": [
                {
                  "id": "vu-2026",
                  "name": "Mùa vụ 2026–2027",
                  "year": 2026
                }
              ],
              "expenses": [
                {
                  "id": "cp-1",
                  "title": "Phân bón NPK Đắk Lắk",
                  "amount": 12500000
                }
              ],
              "harvests": [
                {
                  "id": "th-1",
                  "weightKg": 3200,
                  "moisture": 15.2
                }
              ],
              "prices": [
                {
                  "priceVndKg": 115000,
                  "market": "Buôn Ma Thuột"
                }
              ]
            }
            """;

        // POST /api/nong-ho/{farmId}/snapshot
        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(snapshotPayload))
                .andExpect(status().isOk());

        // GET /api/nong-ho/{farmId}/snapshot
        MvcResult getResult = mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        String responseBody = getResult.getResponse().getContentAsString();
        JsonNode uploadedNode = objectMapper.readTree(snapshotPayload);
        JsonNode downloadedNode = objectMapper.readTree(responseBody);

        assertThat(downloadedNode).isEqualTo(uploadedNode);
        assertThat(downloadedNode.get("farmer").asText()).isEqualTo("Nông hộ Nguyễn Văn Minh");
        assertThat(downloadedNode.get("harvests").get(0).get("weightKg").asInt()).isEqualTo(3200);
    }

    // ==========================================
    // Tier 2 - Boundary & Negative Cases
    // ==========================================

    @Test
    @DisplayName("Tier 2 - Non-existent farmId snapshot returns 204 No Content or 404 Not Found")
    void testGetNonExistentSnapshotReturnsNoContent() throws Exception {
        String nonExistentFarmId = "non-existent-farm-" + UUID.randomUUID();

        mockMvc.perform(get("/api/nong-ho/" + nonExistentFarmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(result -> {
                    int status = result.getResponse().getStatus();
                    assertThat(status).isIn(204, 404);
                });
    }

    @Test
    @DisplayName("Tier 2 - Overwriting snapshot updates stored payload without duplication")
    void testOverwriteSnapshotUpdatesPayload() throws Exception {
        String farmId = "farm-overwrite-" + UUID.randomUUID();

        String version1 = "{\"version\":1,\"status\":\"INITIAL_HARVEST\"}";
        String version2 = "{\"version\":2,\"status\":\"COMPLETED_PROCESSING\"}";

        // Upload version 1
        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(version1))
                .andExpect(status().isOk());

        // Upload version 2
        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(version2))
                .andExpect(status().isOk());

        // Verify version 2 is retrieved
        MvcResult result = mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode responseNode = objectMapper.readTree(result.getResponse().getContentAsString());
        assertThat(responseNode.get("version").asInt()).isEqualTo(2);
        assertThat(responseNode.get("status").asText()).isEqualTo("COMPLETED_PROCESSING");

        // Verify repository only has 1 record for this farmId
        assertThat(farmSnapshotRepository.findById(farmId)).isPresent();
    }

    @Test
    @DisplayName("Tier 2 - Large snapshot payload (stress test with 250+ entries) persists successfully")
    void testLargePayloadSnapshotHandling() throws Exception {
        String farmId = "farm-large-" + UUID.randomUUID();

        StringBuilder sb = new StringBuilder();
        sb.append("{\"farmId\":\"").append(farmId).append("\",\"harvestRecords\":[");
        for (int i = 0; i < 250; i++) {
            if (i > 0) sb.append(",");
            sb.append(String.format("{\"index\":%d,\"weightKg\":%d,\"date\":\"2026-11-%02d\"}",
                    i, 1000 + i, (i % 28) + 1));
        }
        sb.append("]}");
        String largePayload = sb.toString();

        // Upload large payload
        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(largePayload))
                .andExpect(status().isOk());

        // Download and verify count
        MvcResult result = mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode root = objectMapper.readTree(result.getResponse().getContentAsString());
        assertThat(root.get("harvestRecords").size()).isEqualTo(250);
    }

    @Test
    @DisplayName("Tier 2 - Vietnamese UTF-8 characters and special characters preserved accurately")
    void testVietnameseUtf8PayloadPreservation() throws Exception {
        String farmId = "farm-utf8-" + UUID.randomUUID();
        String unicodePayload = """
            {
              "farmer": "Lê Văn H'Hen Niê",
              "province": "Đắk Lắk - Buôn Ma Thuột",
              "notes": "Cà phê Robusta sẻ đặc sản 100% chín cây, sơ chế Honey, phơi giàn trong nhà màng! ☕🌱",
              "symbols": "Đo lường: ~15.5% độ ẩm; tạp chất: ≤ 0.5%; tỷ lệ hạt đen/vỡ: 0%"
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
        assertThat(node.get("province").asText()).isEqualTo("Đắk Lắk - Buôn Ma Thuột");
        assertThat(node.get("notes").asText()).contains("☕🌱");
    }

    @Test
    @DisplayName("Tier 2 - Unauthenticated snapshot requests rejected with 401 or 403")
    void testUnauthenticatedSnapshotAccessRejected() throws Exception {
        String farmId = "farm-anon-" + UUID.randomUUID();

        // GET without token
        mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot"))
                .andExpect(result -> {
                    int status = result.getResponse().getStatus();
                    assertThat(status).isIn(401, 403);
                });

        // POST without token
        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"unauth\":true}"))
                .andExpect(result -> {
                    int status = result.getResponse().getStatus();
                    assertThat(status).isIn(401, 403);
                });
    }

    // ==========================================
    // Tier 3 - Cross-Feature Combinations
    // ==========================================

    @Test
    @DisplayName("Tier 3 - Multi-farm snapshots maintain distinct isolated storage")
    void testMultiFarmSnapshotIsolation() throws Exception {
        String farmA = "farm-alpha-" + UUID.randomUUID();
        String farmB = "farm-beta-" + UUID.randomUUID();

        String payloadA = "{\"farm\":\"ALPHA\",\"areaHa\":3.5}";
        String payloadB = "{\"farm\":\"BETA\",\"areaHa\":7.2}";

        mockMvc.perform(post("/api/nong-ho/" + farmA + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(payloadA))
                .andExpect(status().isOk());

        mockMvc.perform(post("/api/nong-ho/" + farmB + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(payloadB))
                .andExpect(status().isOk());

        // Verify Farm A
        MvcResult resA = mockMvc.perform(get("/api/nong-ho/" + farmA + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk()).andReturn();
        JsonNode nodeA = objectMapper.readTree(resA.getResponse().getContentAsString());
        assertThat(nodeA.get("farm").asText()).isEqualTo("ALPHA");

        // Verify Farm B
        MvcResult resB = mockMvc.perform(get("/api/nong-ho/" + farmB + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk()).andReturn();
        JsonNode nodeB = objectMapper.readTree(resB.getResponse().getContentAsString());
        assertThat(nodeB.get("farm").asText()).isEqualTo("BETA");
    }

    // ==========================================
    // Tier 4 - Real-World Application Scenarios
    // ==========================================

    @Test
    @DisplayName("Tier 4 - Real-world Flutter AppStore sync cycle: initial backup -> offline updates -> restore")
    void testRealWorldMobileAppStoreSyncLifecycle() throws Exception {
        String farmId = "mobile-sync-farm-" + UUID.randomUUID();

        // 1. Mobile initial sync
        String mobileInitialState = """
            {
              "farmer": "Nguyễn Văn Minh",
              "garden": "Đồi Cà Phê 1",
              "seasonId": "vu-2026",
              "currentStage": 0,
              "phoiSayConfirmed": false,
              "seasons": [],
              "expenses": [],
              "harvests": [],
              "prices": []
            }
            """;
        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(mobileInitialState))
                .andExpect(status().isOk());

        // 2. Mobile records offline harvest & expense, then uploads updated snapshot
        String mobileUpdatedState = """
            {
              "farmer": "Nguyễn Văn Minh",
              "garden": "Đồi Cà Phê 1",
              "seasonId": "vu-2026",
              "currentStage": 1,
              "phoiSayConfirmed": true,
              "seasons": [{"id":"vu-2026","name":"Vụ 2026-2027"}],
              "expenses": [{"title":"Tiền thuê nhân công hái","amount":8500000}],
              "harvests": [{"batch":"Đợt 1","weightKg":4500}],
              "prices": [{"price":116000}]
            }
            """;
        mockMvc.perform(post("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(mobileUpdatedState))
                .andExpect(status().isOk());

        // 3. New device logins and downloads latest snapshot
        MvcResult restored = mockMvc.perform(get("/api/nong-ho/" + farmId + "/snapshot")
                        .header("Authorization", "Bearer " + jwtToken))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode restoredNode = objectMapper.readTree(restored.getResponse().getContentAsString());
        assertThat(restoredNode.get("currentStage").asInt()).isEqualTo(1);
        assertThat(restoredNode.get("phoiSayConfirmed").asBoolean()).isTrue();
        assertThat(restoredNode.get("expenses").get(0).get("title").asText()).isEqualTo("Tiền thuê nhân công hái");
        assertThat(restoredNode.get("harvests").get(0).get("weightKg").asInt()).isEqualTo(4500);
    }
}
