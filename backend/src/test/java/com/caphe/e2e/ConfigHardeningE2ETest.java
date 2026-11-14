package com.caphe.e2e;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.yaml.snakeyaml.Yaml;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * E2E tests verifying Configuration Hardening, Sanitization, and Quality Constraints
 * Requirements:
 * - R2.1: Sanitization of application-dev.yml and application-prod.yml with env vars and defaults
 * - R2.2: Presence and structure of jwt.secret and auth.sms.* in application-prod.yml
 * - R2.3: spring.servlet.multipart max-file-size and max-request-size set to 10MB
 * - R5.2: Zero deferred placeholder comments (#chỗ này để làm sau) across repository
 */
public class ConfigHardeningE2ETest {

    private Path resolveConfigPath(String fileName) {
        Path direct = Path.of("src/main/resources", fileName);
        if (Files.exists(direct)) {
            return direct;
        }
        Path fromBackend = Path.of("backend/src/main/resources", fileName);
        if (Files.exists(fromBackend)) {
            return fromBackend;
        }
        return Path.of("c:/Users/Acer/Desktop/caphe/caphe/backend/src/main/resources", fileName);
    }

    private Path resolveRepoRoot() {
        Path direct = Path.of(".");
        if (Files.exists(direct.resolve("pom.xml"))) {
            return direct.resolve("..");
        }
        return direct;
    }

    // ==========================================
    // Tier 1 - Feature Coverage
    // ==========================================

    @Test
    @DisplayName("Tier 1 - R2.1: application-dev.yml sanitization with env vars and fallback defaults")
    void testApplicationDevYmlSanitization() throws IOException {
        Path devPath = resolveConfigPath("application-dev.yml");
        assertThat(devPath).exists();
        String content = Files.readString(devPath);

        // Sensitive credentials must use ${ENV_VAR:default}
        assertThat(content)
                .contains("${DB_URL:")
                .contains("${DB_USERNAME:")
                .contains("${DB_PASSWORD:")
                .contains("${REDIS_HOST:")
                .contains("${REDIS_PORT:")
                .contains("${MAIL_HOST:")
                .contains("${MAIL_PORT:")
                .contains("${MAIL_USERNAME:")
                .contains("${MAIL_PASSWORD:")
                .contains("${JWT_SECRET:")
                .contains("${SMS_PROVIDER_URL:")
                .contains("${SMS_PROVIDER_API_KEY:")
                .contains("${SMS_PROVIDER_SECRET_KEY:");

        // Verify no raw unparameterized passwords or secrets
        assertThat(content).doesNotContain("password: 1234\n");
        assertThat(content).doesNotContain("password: 123456Aa\n");
    }

    @Test
    @DisplayName("Tier 1 - R2.2: application-prod.yml contains jwt.secret and auth.sms.*")
    void testApplicationProdYmlContainsJwtAndSmsConfig() throws IOException {
        Path prodPath = resolveConfigPath("application-prod.yml");
        assertThat(prodPath).exists();
        String content = Files.readString(prodPath);

        // JWT configuration must be present
        assertThat(content)
                .contains("jwt:")
                .contains("secret: ${JWT_SECRET}")
                .contains("expiration-ms:");

        // SMS configuration must be present
        assertThat(content)
                .contains("auth:")
                .contains("sms:")
                .contains("provider-url:")
                .contains("api-key: ${SMS_PROVIDER_API_KEY}")
                .contains("secret-key: ${SMS_PROVIDER_SECRET_KEY}")
                .contains("brandname: ${SMS_BRANDNAME}");

        // Production credentials must use environment variables
        assertThat(content)
                .contains("url: ${DB_URL}")
                .contains("username: ${DB_USERNAME}")
                .contains("password: ${DB_PASSWORD}");
    }

    @Test
    @DisplayName("Tier 1 - R2.3: Multipart file limits reduced to 10MB in dev and prod configs")
    void testMultipartLimitsSetTo10MB() throws IOException {
        Path devPath = resolveConfigPath("application-dev.yml");
        Path prodPath = resolveConfigPath("application-prod.yml");

        String devContent = Files.readString(devPath);
        String prodContent = Files.readString(prodPath);

        // Verify neither contains the bloated 10,000,000 MB limit
        assertThat(devContent).doesNotContain("10000000MB");
        assertThat(prodContent).doesNotContain("10000000MB");

        // Verify dev limit
        assertThat(devContent)
                .contains("max-file-size: 10MB")
                .contains("max-request-size: 10MB");

        // Verify prod limit
        assertThat(prodContent)
                .contains("max-file-size: 10MB")
                .contains("max-request-size: 10MB");
    }

    @Test
    @DisplayName("Tier 1 - R5.2: Zero deferred placeholder comments (#chỗ này để làm sau)")
    void testZeroDeferredPlaceholderCommentsInBackend() throws IOException {
        Path repoRoot = resolveRepoRoot();
        List<Path> offendingFiles;

        try (Stream<Path> stream = Files.walk(repoRoot)) {
            offendingFiles = stream
                    .filter(Files::isRegularFile)
                    .filter(p -> {
                        String name = p.getFileName().toString().toLowerCase();
                        return name.endsWith(".java") || name.endsWith(".yml") || name.endsWith(".yaml")
                                || name.endsWith(".dart") || name.endsWith(".xml");
                    })
                    .filter(p -> !p.toString().contains(".agents") && !p.toString().contains(".git")
                            && !p.toString().contains("target") && !p.toString().contains(".system_generated")
                            && !p.getFileName().toString().contains("ConfigHardeningE2ETest"))
                    .filter(p -> {
                        try {
                            String targetPhrase = "chỗ này " + "để làm sau";
                            String c = Files.readString(p);
                            return c.contains(targetPhrase);
                        } catch (Exception e) {
                            return false;
                        }
                    })
                    .toList();
        }

        assertThat(offendingFiles)
                .withFailMessage("Found deferred comments 'chỗ này để làm sau' in files: %s", offendingFiles)
                .isEmpty();
    }

    // ==========================================
    // Tier 2 - Boundary & Corner Cases
    // ==========================================

    @Test
    @DisplayName("Tier 2 - Yaml syntax integrity: both files must parse without syntax errors")
    void testYamlSyntaxIntegrity() throws IOException {
        Yaml yaml = new Yaml();

        Path devPath = resolveConfigPath("application-dev.yml");
        Map<String, Object> devMap = yaml.load(Files.readString(devPath));
        assertThat(devMap).isNotNull().isNotEmpty();

        Path prodPath = resolveConfigPath("application-prod.yml");
        Map<String, Object> prodMap = yaml.load(Files.readString(prodPath));
        assertThat(prodMap).isNotNull().isNotEmpty();
    }

    @Test
    @DisplayName("Tier 2 - Boundary: Multipart limits match exact 10MB standard format")
    @SuppressWarnings("unchecked")
    void testMultipartExactStructure() throws IOException {
        Yaml yaml = new Yaml();

        Map<String, Object> dev = yaml.load(Files.readString(resolveConfigPath("application-dev.yml")));
        Map<String, Object> devSpring = (Map<String, Object>) dev.get("spring");
        Map<String, Object> devServlet = (Map<String, Object>) devSpring.get("servlet");
        Map<String, Object> devMultipart = (Map<String, Object>) devServlet.get("multipart");

        assertThat(devMultipart.get("max-file-size")).isEqualTo("10MB");
        assertThat(devMultipart.get("max-request-size")).isEqualTo("10MB");

        Map<String, Object> prod = yaml.load(Files.readString(resolveConfigPath("application-prod.yml")));
        Map<String, Object> prodSpring = (Map<String, Object>) prod.get("spring");
        Map<String, Object> prodServlet = (Map<String, Object>) prodSpring.get("servlet");
        Map<String, Object> prodMultipart = (Map<String, Object>) prodServlet.get("multipart");

        assertThat(prodMultipart.get("max-file-size")).isEqualTo("10MB");
        assertThat(prodMultipart.get("max-request-size")).isEqualTo("10MB");
    }

    // ==========================================
    // Tier 3 - Cross-Feature Combinations
    // ==========================================

    @Test
    @DisplayName("Tier 3 - Config parity: Dev and Prod define matching top-level keys")
    void testDevAndProdConfigParity() throws IOException {
        Yaml yaml = new Yaml();
        Map<String, Object> dev = yaml.load(Files.readString(resolveConfigPath("application-dev.yml")));
        Map<String, Object> prod = yaml.load(Files.readString(resolveConfigPath("application-prod.yml")));

        // Both must configure spring, jwt, and auth
        assertThat(dev).containsKey("spring").containsKey("jwt").containsKey("auth");
        assertThat(prod).containsKey("spring").containsKey("jwt").containsKey("auth");
    }

    // ==========================================
    // Tier 4 - Production Readiness
    // ==========================================

    @Test
    @DisplayName("Tier 4 - Production secret containment: prod yml contains no hardcoded passwords")
    void testProdContainsNoHardcodedSecrets() throws IOException {
        Path prodPath = resolveConfigPath("application-prod.yml");
        String content = Files.readString(prodPath);

        // Ensure no plaintext default secrets exist in prod
        assertThat(content).doesNotContain("1234");
        assertThat(content).doesNotContain("123456Aa");
        assertThat(content).doesNotContain("044C647C5502C55FF247560570E720");
        assertThat(content).doesNotContain("73D0E8B5A0F0B79AB38326BD0B86B9");
    }
}
