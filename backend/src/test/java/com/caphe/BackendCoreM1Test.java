package com.caphe;

import com.caphe.config.NongHoUserDetails;
import com.caphe.dto.AuthResponse;
import com.caphe.dto.LoginRequest;
import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import com.caphe.dto.PhieuChotGiaRequest;
import com.caphe.dto.PhieuChotGiaResponse;
import com.caphe.dto.RegisterRequest;
import com.caphe.entity.KhoanUngTruoc;
import com.caphe.entity.MuaVu;
import com.caphe.entity.NongHo;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.exception.AuthException;
import com.caphe.exception.GlobalExceptionHandler;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.KhoanUngTruocRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NongHoRepository;
import com.caphe.service.HttpSmsGatewayService;
import com.caphe.service.OtpAuthService;
import com.caphe.service.PhieuCanTruDotapService;
import com.caphe.service.PhieuChotGiaService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;

import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
public class BackendCoreM1Test {

    @Autowired
    private PhieuCanTruDotapService phieuCanTruDotapService;

    @Autowired
    private PhieuChotGiaService phieuChotGiaService;

    @Autowired
    private NongHoRepository nongHoRepository;

    @Autowired
    private MuaVuRepository muaVuRepository;

    @Autowired
    private DaiLyKyGuiRepository daiLyRepository;

    @Autowired
    private KhoanUngTruocRepository khoanUngTruocRepository;

    @Autowired
    private CorsConfigurationSource corsConfigurationSource;

    @Autowired
    private OtpAuthService otpAuthService;

    private NongHo testFarmer;
    private MuaVu testMuaVu;
    private SoDaiLyKyGui testDealer;

    @BeforeEach
    void setUp() {
        testFarmer = nongHoRepository.save(NongHo.builder()
                .hoTen("Nông Hộ Test M1")
                .soDienThoai("+84911223344")
                .email("testm1@caphe.vn")
                .build());

        NongHoUserDetails userDetails = new NongHoUserDetails(
                testFarmer.getId(),
                testFarmer.getSoDienThoai(),
                List.of()
        );
        UsernamePasswordAuthenticationToken auth =
                new UsernamePasswordAuthenticationToken(userDetails, null, userDetails.getAuthorities());
        SecurityContextHolder.getContext().setAuthentication(auth);

        testMuaVu = muaVuRepository.save(MuaVu.builder()
                .nongHo(testFarmer)
                .tenMuaVu("Mùa Vụ 2026-2027 M1")
                .namCanhTac(2026)
                .trangThai("Đang thu hoạch")
                .build());

        testDealer = daiLyRepository.save(SoDaiLyKyGui.builder()
                .nongHo(testFarmer)
                .tenDaiLy("Đại Lý Cà Phê M1")
                .soDienThoai("0987654321")
                .tongTonKhoNguyenKg(new BigDecimal("100.00"))
                .trangThaiSo("Đang hoạt động")
                .build());
    }

    @AfterEach
    void tearDown() {
        SecurityContextHolder.clearContext();
    }

    @Test
    @DisplayName("Task 1: Weighing slip creation increments dealer inventory")
    void testWeighingSlipIncrementsDealerInventory() {
        BigDecimal initialStock = testDealer.getTongTonKhoNguyenKg();
        assertThat(initialStock).isEqualByComparingTo("100.00");

        BigDecimal netWeight = new BigDecimal("250.50");
        PhieuCanTruDotapRequest request = new PhieuCanTruDotapRequest(
                new BigDecimal("260.00"),
                BigDecimal.ZERO,
                BigDecimal.valueOf(10),
                new BigDecimal("0.50"),
                new BigDecimal("255.00"),
                new BigDecimal("15.0"),
                new BigDecimal("0.1"),
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                new BigDecimal("4.50"),
                netWeight,
                new BigDecimal("110000"),
                new BigDecimal("27555000"),
                "Cà nhân",
                LocalDate.now(),
                testMuaVu.getId(),
                testDealer.getId()
        );

        PhieuCanTruDotapResponse response = phieuCanTruDotapService.create(request);
        assertThat(response).isNotNull();
        assertThat(response.id()).isNotNull();

        SoDaiLyKyGui updatedDealer = daiLyRepository.findById(testDealer.getId()).orElseThrow();
        assertThat(updatedDealer.getTongTonKhoNguyenKg())
                .isEqualByComparingTo(initialStock.add(netWeight));
        assertThat(updatedDealer.getTongTonKhoNguyenKg())
                .isEqualByComparingTo("350.50");
    }

    @Test
    @DisplayName("Task 1: Weighing slip creation handles null initial dealer inventory cleanly")
    void testWeighingSlipHandlesNullInitialInventory() {
        testDealer.setTongTonKhoNguyenKg(null);
        daiLyRepository.save(testDealer);

        BigDecimal netWeight = new BigDecimal("500.00");
        PhieuCanTruDotapRequest request = new PhieuCanTruDotapRequest(
                new BigDecimal("500.00"),
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                new BigDecimal("500.00"),
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                netWeight,
                new BigDecimal("100000"),
                new BigDecimal("50000000"),
                "Cà nhân",
                LocalDate.now(),
                testMuaVu.getId(),
                testDealer.getId()
        );

        phieuCanTruDotapService.create(request);

        SoDaiLyKyGui updatedDealer = daiLyRepository.findById(testDealer.getId()).orElseThrow();
        assertThat(updatedDealer.getTongTonKhoNguyenKg()).isEqualByComparingTo("500.00");
    }

    @Test
    @DisplayName("Task 2: Price settlement creation deducts dealer advance debt in FIFO order and sets daTatToan")
    void testPriceSettlementDeductsAdvancesInFifoOrderAndSetsDaTatToan() {
        // Create Advance 1: 30M, taken on 2026-09-01
        KhoanUngTruoc adv1 = khoanUngTruocRepository.save(KhoanUngTruoc.builder()
                .daiLy(testDealer)
                .loaiUng("Tiền mặt")
                .soTienGoc(new BigDecimal("30000000"))
                .duNoConLai(new BigDecimal("30000000"))
                .laiSuatThoaThuan(new BigDecimal("0.8"))
                .ngayUng(LocalDate.of(2026, 9, 1))
                .daTatToan(false)
                .build());

        // Create Advance 2: 50M, taken on 2026-10-01
        KhoanUngTruoc adv2 = khoanUngTruocRepository.save(KhoanUngTruoc.builder()
                .daiLy(testDealer)
                .loaiUng("Phân bón")
                .soTienGoc(new BigDecimal("50000000"))
                .duNoConLai(new BigDecimal("50000000"))
                .laiSuatThoaThuan(new BigDecimal("0.8"))
                .ngayUng(LocalDate.of(2026, 10, 1))
                .daTatToan(false)
                .build());

        // Deduct 40M total -> should fully pay off adv1 (30M) and deduct 10M from adv2 (leaving 40M)
        PhieuChotGiaRequest settlementRequest = new PhieuChotGiaRequest(
                new BigDecimal("2000.00"),
                new BigDecimal("115000"),
                new BigDecimal("230000000"),
                new BigDecimal("40000000"), // tienGocCanTru = 40M
                BigDecimal.ZERO,
                new BigDecimal("190000000"),
                LocalDate.of(2026, 11, 15),
                testDealer.getId(),
                testMuaVu.getId()
        );

        PhieuChotGiaResponse response = phieuChotGiaService.create(settlementRequest);
        assertThat(response).isNotNull();

        KhoanUngTruoc updatedAdv1 = khoanUngTruocRepository.findById(adv1.getId()).orElseThrow();
        assertThat(updatedAdv1.getDuNoConLai()).isEqualByComparingTo(BigDecimal.ZERO);
        assertThat(updatedAdv1.getDaTatToan()).isTrue();

        KhoanUngTruoc updatedAdv2 = khoanUngTruocRepository.findById(adv2.getId()).orElseThrow();
        assertThat(updatedAdv2.getDuNoConLai()).isEqualByComparingTo(new BigDecimal("40000000"));
        assertThat(updatedAdv2.getDaTatToan()).isFalse();
    }

    @Test
    @DisplayName("Task 3: GlobalExceptionHandler returns both message and error keys")
    void testGlobalExceptionHandlerReturnsBothMessageAndErrorKeys() {
        GlobalExceptionHandler handler = new GlobalExceptionHandler();

        // 1. AuthException
        AuthException authEx = new AuthException(HttpStatus.UNAUTHORIZED, "Phiên đăng nhập hết hạn");
        ResponseEntity<Map<String, String>> authResponse = handler.handleAuth(authEx);
        assertThat(authResponse.getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED);
        assertThat(authResponse.getBody()).isNotNull();
        assertThat(authResponse.getBody()).containsKey("message");
        assertThat(authResponse.getBody()).containsKey("error");
        assertThat(authResponse.getBody().get("message")).isEqualTo("Phiên đăng nhập hết hạn");
        assertThat(authResponse.getBody().get("error")).isEqualTo("Phiên đăng nhập hết hạn");

        // 2. ResourceNotFoundException
        ResourceNotFoundException notFoundEx = new ResourceNotFoundException("SoDaiLyKyGui", UUID.randomUUID());
        Map<String, String> notFoundResponse = handler.handleNotFound(notFoundEx);
        assertThat(notFoundResponse).containsKey("message");
        assertThat(notFoundResponse).containsKey("error");
        assertThat(notFoundResponse.get("message")).contains("not found");
        assertThat(notFoundResponse.get("error")).contains("not found");

        // 3. Validation Exception
        org.springframework.validation.BeanPropertyBindingResult bindingResult =
                new org.springframework.validation.BeanPropertyBindingResult(new Object(), "testObject");
        bindingResult.addError(new org.springframework.validation.FieldError("testObject", "soDienThoai", "không được để trống"));
        org.springframework.web.bind.MethodArgumentNotValidException valEx =
                new org.springframework.web.bind.MethodArgumentNotValidException(null, bindingResult);
        Map<String, String> valResponse = handler.handleValidation(valEx);
        assertThat(valResponse).containsKey("message");
        assertThat(valResponse).containsKey("error");
        assertThat(valResponse.get("message")).contains("soDienThoai: không được để trống");
        assertThat(valResponse.get("error")).contains("soDienThoai: không được để trống");

        // 4. General Exception fallback
        Exception genericEx = new RuntimeException("Lỗi máy chủ nội bộ");
        Map<String, String> generalResponse = handler.handleGeneralException(genericEx);
        assertThat(generalResponse).containsKey("message");
        assertThat(generalResponse).containsKey("error");
        assertThat(generalResponse.get("message")).isEqualTo("Lỗi máy chủ nội bộ");
        assertThat(generalResponse.get("error")).isEqualTo("Lỗi máy chủ nội bộ");
    }

    @Test
    @DisplayName("Task 4: OtpAuthService.normalize validates null, empty, and invalid formats")
    void testOtpAuthServiceNormalizeValidation() {
        // Null test
        AuthException nullEx = assertThrows(AuthException.class, () -> OtpAuthService.normalize(null));
        assertThat(nullEx.getStatus()).isEqualTo(HttpStatus.BAD_REQUEST);
        assertThat(nullEx.getMessage()).isEqualTo("Số điện thoại không hợp lệ");

        // Blank tests
        AuthException emptyEx = assertThrows(AuthException.class, () -> OtpAuthService.normalize(""));
        assertThat(emptyEx.getStatus()).isEqualTo(HttpStatus.BAD_REQUEST);

        AuthException whitespaceEx = assertThrows(AuthException.class, () -> OtpAuthService.normalize("   "));
        assertThat(whitespaceEx.getStatus()).isEqualTo(HttpStatus.BAD_REQUEST);

        // Valid phone normalization
        assertThat(OtpAuthService.normalize("0912345678")).isEqualTo("+84912345678");
        assertThat(OtpAuthService.normalize("+84912345678")).isEqualTo("+84912345678");
    }

    @Test
    @DisplayName("Task 4: HttpSmsGatewayService handles template formatting and brandname fallback")
    void testHttpSmsGatewayServiceConfiguration() {
        HttpSmsGatewayService service = new HttpSmsGatewayService(null);

        // When unconfigured, throws IllegalStateException without requiring brandname
        IllegalStateException ex = assertThrows(IllegalStateException.class, () -> service.sendOtp("0912345678", "123456"));
        assertThat(ex.getMessage()).contains("SMS_PROVIDER_URL");
        assertThat(ex.getMessage()).doesNotContain("SMS_PROVIDER_BRANDNAME");
    }

    @Test
    @DisplayName("Feature 12: Verification that unmapped DaiLyKyGui.java is removed from codebase")
    void testUnmappedDaiLyKyGuiEntityIsRemoved() {
        // 1. Verify class cannot be loaded via reflection
        assertThrows(ClassNotFoundException.class, () -> Class.forName("com.caphe.entity.DaiLyKyGui"));

        // 2. Verify file does not exist on disk
        Path entityFile = Path.of("src/main/java/com/caphe/entity/DaiLyKyGui.java");
        assertThat(Files.exists(entityFile)).isFalse();
    }

    @Test
    @DisplayName("Feature 12: Verification of CORS configuration source and allowed origins properties")
    void testCorsConfigurationProperties() {
        // 1. Verify autowired CorsConfigurationSource from Spring context
        assertThat(corsConfigurationSource).isNotNull();
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setRequestURI("/api/v1/coffee-price");
        request.setMethod("GET");

        CorsConfiguration resolvedConfig = corsConfigurationSource.getCorsConfiguration(request);
        assertThat(resolvedConfig).isNotNull();
        assertThat(resolvedConfig.getAllowCredentials()).isTrue();
        assertThat(resolvedConfig.getAllowedMethods()).contains("GET", "POST", "PUT", "DELETE", "OPTIONS");
        assertThat(resolvedConfig.getAllowedOriginPatterns())
                .contains("https://acf.anhchuno.id.vn", "http://localhost:*")
                .doesNotContain("*");
    }

    @Test
    @DisplayName("Password auth: register hashes password with BCrypt, rejects duplicates, and authenticates")
    void testRegisterAndPasswordLoginWithBcryptAndDuplicateRejection() {
        AuthResponse registered = otpAuthService.register(new RegisterRequest(
                "Nguyễn Văn Test",
                "0988112233",
                "matkhau123",
                "Đắk Lắk"
        ));
        assertThat(registered.accessToken()).isNotBlank();

        NongHo saved = nongHoRepository.findBySoDienThoai("+84988112233").orElseThrow();
        assertThat(saved.getMatKhau()).isNotEqualTo("matkhau123");
        assertThat(saved.getMatKhau()).startsWith("$2");

        AuthException dupEx = assertThrows(AuthException.class, () -> otpAuthService.register(new RegisterRequest(
                "Người khác",
                "0988112233",
                "matkhau456",
                "Lâm Đồng"
        )));
        assertThat(dupEx.getStatus()).isEqualTo(HttpStatus.CONFLICT);

        AuthResponse loggedIn = otpAuthService.loginWithPassword(new LoginRequest("0988112233", "matkhau123"));
        assertThat(loggedIn.accessToken()).isNotBlank();

        AuthException wrongPassEx = assertThrows(AuthException.class, () ->
                otpAuthService.loginWithPassword(new LoginRequest("0988112233", "sai-mat-khau")));
        assertThat(wrongPassEx.getStatus()).isEqualTo(HttpStatus.UNAUTHORIZED);
    }

    @Test
    @DisplayName("Price settlement delete restores deducted KhoanUngTruoc balance and resets daTatToan")
    void testPriceSettlementDeleteRestoresDealerAdvances() {
        KhoanUngTruoc advance = khoanUngTruocRepository.save(KhoanUngTruoc.builder()
                .daiLy(testDealer)
                .loaiUng("Tiền mặt")
                .soTienGoc(new BigDecimal("30000000"))
                .duNoConLai(new BigDecimal("30000000"))
                .laiSuatThoaThuan(new BigDecimal("0.8"))
                .ngayUng(LocalDate.of(2026, 9, 10))
                .daTatToan(false)
                .build());

        PhieuChotGiaRequest req = new PhieuChotGiaRequest(
                new BigDecimal("100.00"),
                new BigDecimal("350000"),
                new BigDecimal("35000000"),
                new BigDecimal("30000000"),
                BigDecimal.ZERO,
                new BigDecimal("5000000"),
                LocalDate.of(2026, 11, 20),
                testDealer.getId(),
                testMuaVu.getId()
        );

        PhieuChotGiaResponse created = phieuChotGiaService.create(req);
        KhoanUngTruoc afterCreate = khoanUngTruocRepository.findById(advance.getId()).orElseThrow();
        assertThat(afterCreate.getDuNoConLai()).isEqualByComparingTo(BigDecimal.ZERO);
        assertThat(afterCreate.getDaTatToan()).isTrue();

        phieuChotGiaService.delete(created.id());
        KhoanUngTruoc afterDelete = khoanUngTruocRepository.findById(advance.getId()).orElseThrow();
        assertThat(afterDelete.getDuNoConLai()).isEqualByComparingTo(new BigDecimal("30000000"));
        assertThat(afterDelete.getDaTatToan()).isFalse();
    }
}
