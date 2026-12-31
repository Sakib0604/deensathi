package com.studio71.deensathi.jobs.backup;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.JobFailure;
import java.security.KeyPairGenerator;
import java.util.Base64;
import org.junit.jupiter.api.Test;

class BackupCipherTest {
    /** The two keys as openssl writes them. */
    record Pems(String open, String secret) {
        static Pems generate(int bits) {
            try {
                var generator = KeyPairGenerator.getInstance("RSA");
                generator.initialize(bits);
                var pair = generator.generateKeyPair();
                return new Pems(
                        pem("PUBLIC", pair.getPublic().getEncoded()), pem("PRIVATE", pair.getPrivate().getEncoded()));
            } catch (java.security.NoSuchAlgorithmException e) {
                throw new IllegalStateException(e);
            }
        }

        private static String pem(String kind, byte[] bytes) {
            return "-----BEGIN " + kind + " KEY-----\n"
                    + Base64.getMimeEncoder(64, "\n".getBytes()).encodeToString(bytes)
                    + "\n-----END " + kind + " KEY-----\n";
        }
    }

    private static final Pems KEYS = Pems.generate(3072);

    @Test
    void onlyTheRightKeyOpensAnUntouchedFile() {
        var content = "নাম".repeat(1000).getBytes();
        var file = BackupCipher.lock(content, BackupCipher.publicKey(KEYS.open()));
        var key = BackupCipher.privateKey(KEYS.secret());
        assertThat(BackupCipher.open(file, key)).isEqualTo(content);
        assertThat(BackupCipher.lock(content, BackupCipher.publicKey(KEYS.open()))).isNotEqualTo(file);

        var other = BackupCipher.privateKey(Pems.generate(3072).secret());
        assertThatThrownBy(() -> BackupCipher.open(file, other)).isInstanceOf(JobFailure.class);
        for (var at : new int[] {0, 4, 10, 6 + 384 + 1, file.length - 1}) {
            var changed = file.clone();
            changed[at] ^= 1;
            assertThatThrownBy(() -> BackupCipher.open(changed, key)).as("byte %s", at).isInstanceOf(JobFailure.class);
        }
        for (var length : new int[] {0, 3, 5, 100, file.length - 1}) {
            var cut = java.util.Arrays.copyOf(file, length);
            assertThatThrownBy(() -> BackupCipher.open(cut, key)).as("%s bytes", length).isInstanceOf(JobFailure.class);
        }
    }

    @Test
    void refusesWrongAndWeakKeys() {
        for (var bad : new String[] {"", "x", KEYS.secret(), Pems.generate(2048).open()}) {
            assertThatThrownBy(() -> BackupCipher.publicKey(bad)).isInstanceOf(JobFailure.class);
        }
        assertThatThrownBy(() -> BackupCipher.privateKey(KEYS.open())).isInstanceOf(JobFailure.class);
    }
}
