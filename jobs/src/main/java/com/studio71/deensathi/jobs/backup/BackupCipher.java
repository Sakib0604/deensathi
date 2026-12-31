package com.studio71.deensathi.jobs.backup;

import com.studio71.deensathi.jobs.JobFailure;
import java.nio.BufferUnderflowException;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.KeyFactory;
import java.security.PrivateKey;
import java.security.PublicKey;
import java.security.SecureRandom;
import java.security.interfaces.RSAKey;
import java.security.spec.MGF1ParameterSpec;
import java.security.spec.PKCS8EncodedKeySpec;
import java.security.spec.X509EncodedKeySpec;
import java.util.Base64;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.OAEPParameterSpec;
import javax.crypto.spec.PSource;
import javax.crypto.spec.SecretKeySpec;

/**
 * Locks a backup so that only the owner's private key opens it: a new
 * AES-256-GCM key each time, itself locked with RSA-OAEP. GitHub only ever
 * has the public key, which can't open anything.
 *
 * <p>File: "DSB1", length of the locked key (2 bytes), locked key, nonce (12
 * bytes), content. Changing any part makes it unreadable.
 */
final class BackupCipher {
    private static final byte[] MAGIC = "DSB1".getBytes(StandardCharsets.US_ASCII);
    private static final int NONCE = 12;
    private static final int MIN_BITS = 3072;
    private static final OAEPParameterSpec OAEP =
            new OAEPParameterSpec("SHA-256", "MGF1", MGF1ParameterSpec.SHA256, PSource.PSpecified.DEFAULT);

    private BackupCipher() {}

    static PublicKey publicKey(String pem) {
        return parse(pem, "PUBLIC", bytes -> KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(bytes)));
    }

    static PrivateKey privateKey(String pem) {
        return parse(
                pem, "PRIVATE", bytes -> KeyFactory.getInstance("RSA").generatePrivate(new PKCS8EncodedKeySpec(bytes)));
    }

    private interface Reader<K> {
        K read(byte[] bytes) throws GeneralSecurityException;
    }

    private static <K> K parse(String pem, String kind, Reader<K> reader) {
        var begin = "-----BEGIN " + kind + " KEY-----";
        try {
            if (!pem.strip().startsWith(begin)) throw new IllegalArgumentException();
            var base64 = pem.replace(begin, "").replace("-----END " + kind + " KEY-----", "");
            var key = reader.read(Base64.getMimeDecoder().decode(base64));
            if (((RSAKey) key).getModulus().bitLength() < MIN_BITS) throw new IllegalArgumentException();
            return key;
        } catch (IllegalArgumentException | GeneralSecurityException e) {
            // Without the cause: it could quote the key.
            throw new JobFailure("The backup's " + kind.toLowerCase() + " key can't be used (jobs/README.md)");
        }
    }

    static byte[] lock(byte[] content, PublicKey key) {
        try {
            var generator = KeyGenerator.getInstance("AES");
            generator.init(256);
            var secret = generator.generateKey();
            var rsa = rsa(Cipher.ENCRYPT_MODE, key);
            var lockedKey = rsa.doFinal(secret.getEncoded());
            var nonce = new byte[NONCE];
            new SecureRandom().nextBytes(nonce);
            var aes = Cipher.getInstance("AES/GCM/NoPadding");
            aes.init(Cipher.ENCRYPT_MODE, secret, new GCMParameterSpec(128, nonce));
            aes.updateAAD(MAGIC);
            var locked = aes.doFinal(content);
            return ByteBuffer.allocate(MAGIC.length + 2 + lockedKey.length + NONCE + locked.length)
                    .put(MAGIC)
                    .putShort((short) lockedKey.length)
                    .put(lockedKey)
                    .put(nonce)
                    .put(locked)
                    .array();
        } catch (GeneralSecurityException e) {
            throw new JobFailure("The backup can't be encrypted");
        }
    }

    static byte[] open(byte[] file, PrivateKey key) {
        try {
            var in = ByteBuffer.wrap(file);
            if (!java.util.Arrays.equals(take(in, MAGIC.length), MAGIC)) {
                throw new JobFailure("This isn't a backup file");
            }
            var secret = new SecretKeySpec(
                    rsa(Cipher.DECRYPT_MODE, key).doFinal(take(in, Short.toUnsignedInt(in.getShort()))), "AES");
            var aes = Cipher.getInstance("AES/GCM/NoPadding");
            aes.init(Cipher.DECRYPT_MODE, secret, new GCMParameterSpec(128, take(in, NONCE)));
            aes.updateAAD(MAGIC);
            return aes.doFinal(take(in, in.remaining()));
        } catch (GeneralSecurityException | BufferUnderflowException | IllegalArgumentException e) {
            throw new JobFailure("The backup can't be opened: another key, or a damaged file");
        }
    }

    private static Cipher rsa(int mode, java.security.Key key) throws GeneralSecurityException {
        var rsa = Cipher.getInstance("RSA/ECB/OAEPWithSHA-256AndMGF1Padding");
        rsa.init(mode, key, OAEP);
        return rsa;
    }

    private static byte[] take(ByteBuffer in, int length) {
        if (length > in.remaining()) throw new BufferUnderflowException();
        var bytes = new byte[length];
        in.get(bytes);
        return bytes;
    }
}
