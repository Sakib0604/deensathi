package com.studio71.deensathi.jobs.google;

import com.studio71.deensathi.jobs.JobFailure;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.KeyFactory;
import java.security.PrivateKey;
import java.security.Signature;
import java.security.spec.PKCS8EncodedKeySpec;
import java.time.Instant;
import java.util.Base64;
import java.util.Map;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.json.JsonMapper;

/** A service account key, only ever in memory. */
public record ServiceAccount(String projectId, String email, PrivateKey key, JsonMapper json) {
    private static final String TOKEN_URL = "https://oauth2.googleapis.com/token";
    private static final String SCOPES = "https://www.googleapis.com/auth/datastore"
            + " https://www.googleapis.com/auth/firebase.remoteconfig"
            + " https://www.googleapis.com/auth/firebase.messaging"
            + " https://www.googleapis.com/auth/monitoring.read";

    public static ServiceAccount parse(String text, JsonMapper json) {
        try {
            var node = json.readTree(text);
            var pem = node.path("private_key").asString("")
                    .replaceAll("-----(BEGIN|END) PRIVATE KEY-----", "")
                    .replaceAll("\\s", "");
            var key = KeyFactory.getInstance("RSA")
                    .generatePrivate(new PKCS8EncodedKeySpec(Base64.getDecoder().decode(pem)));
            return new ServiceAccount(
                    node.path("project_id").asString(""), node.path("client_email").asString(""), key, json);
        } catch (JacksonException | IllegalArgumentException | GeneralSecurityException e) {
            // Without the cause: it could quote the key.
            throw new JobFailure("The service account key can't be read");
        }
    }

    /** A signed request for an access token (RFC 7523). */
    String assertion(Instant now) {
        var claims = json.createObjectNode()
                .put("iss", email)
                .put("scope", SCOPES)
                .put("aud", TOKEN_URL)
                .put("iat", now.getEpochSecond())
                .put("exp", now.getEpochSecond() + 600);
        var unsigned = base64("{\"alg\":\"RS256\",\"typ\":\"JWT\"}".getBytes(StandardCharsets.UTF_8))
                + "." + base64(claims.toString().getBytes(StandardCharsets.UTF_8));
        try {
            var signature = Signature.getInstance("SHA256withRSA");
            signature.initSign(key);
            signature.update(unsigned.getBytes(StandardCharsets.US_ASCII));
            return unsigned + "." + base64(signature.sign());
        } catch (GeneralSecurityException e) {
            throw new JobFailure("The service account key can't sign");
        }
    }

    public String accessToken(GoogleHttp http) {
        var body = "grant_type=" + URLEncoder.encode(
                        "urn:ietf:params:oauth:grant-type:jwt-bearer", StandardCharsets.UTF_8)
                + "&assertion=" + assertion(Instant.now());
        return http.send("POST", TOKEN_URL, Map.of(), "application/x-www-form-urlencoded", body)
                .orFail("Signing in")
                .path("access_token")
                .asString();
    }

    private static String base64(byte[] bytes) {
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    @Override
    public String toString() {
        return "ServiceAccount[" + projectId + "]"; // never the key
    }
}
