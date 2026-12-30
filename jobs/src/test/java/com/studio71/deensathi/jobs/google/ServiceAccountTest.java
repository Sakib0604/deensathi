package com.studio71.deensathi.jobs.google;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.JobFailure;
import java.nio.charset.StandardCharsets;
import java.security.KeyPairGenerator;
import java.security.Signature;
import java.time.Instant;
import java.util.Base64;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

class ServiceAccountTest {
    private final JsonMapper json = JsonMapper.builder().build();

    @Test
    void signsAShortRequestThatThePublicKeyConfirms() throws Exception {
        var generator = KeyPairGenerator.getInstance("RSA");
        generator.initialize(2048);
        var pair = generator.generateKeyPair();
        var pem = "-----BEGIN PRIVATE KEY-----\n"
                + Base64.getMimeEncoder().encodeToString(pair.getPrivate().getEncoded())
                + "\n-----END PRIVATE KEY-----\n";
        var account = ServiceAccount.parse(
                json.createObjectNode()
                        .put("project_id", "p")
                        .put("client_email", "job@p")
                        .put("private_key", pem)
                        .toString(),
                json);

        var parts = account.assertion(Instant.ofEpochSecond(1000)).split("\\.");
        var claims = json.readTree(Base64.getUrlDecoder().decode(parts[1]));
        assertThat(claims.path("iss").asString()).isEqualTo("job@p");
        assertThat(claims.path("exp").asLong()).isEqualTo(1600);
        var check = Signature.getInstance("SHA256withRSA");
        check.initVerify(pair.getPublic());
        check.update((parts[0] + "." + parts[1]).getBytes(StandardCharsets.US_ASCII));
        assertThat(check.verify(Base64.getUrlDecoder().decode(parts[2]))).isTrue();
        assertThat(account.toString()).isEqualTo("ServiceAccount[p]");
    }

    @Test
    void aBadKeyIsNeverQuoted() {
        for (var bad : new String[] {"secret-text", "{\"private_key\":\"secret-text\"}", "{}"}) {
            assertThatThrownBy(() -> ServiceAccount.parse(bad, json))
                    .isInstanceOf(JobFailure.class)
                    .hasNoCause()
                    .message()
                    .doesNotContain("secret");
        }
    }
}
