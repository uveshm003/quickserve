package com.quickserve.config;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;

@Configuration
public class FirebaseConfig {

    @Value("${firebase.database-url}")
    private String databaseUrl;

    @Value("${firebase.credentials-path}")
    private String credentialsPath;

    @PostConstruct
    public void initialize() {

        try {

            if (!FirebaseApp.getApps().isEmpty()) {
                return;
            }

            FirebaseOptions options =
                    FirebaseOptions.builder()
                            .setCredentials(loadCredentials())
                            .setDatabaseUrl(databaseUrl)
                            .build();

            FirebaseApp.initializeApp(options);

        } catch (Exception ex) {
            throw new RuntimeException(
                    "Failed to initialize Firebase",
                    ex
            );
        }
    }

    /**
     * Reads the service-account key from FIREBASE_CREDENTIALS_PATH when it is set,
     * and otherwise falls back to Google's application default credentials
     * (GOOGLE_APPLICATION_CREDENTIALS). The key is never bundled in the jar.
     */
    private GoogleCredentials loadCredentials() throws IOException {
        if (credentialsPath == null || credentialsPath.isBlank()) {
            return GoogleCredentials.getApplicationDefault();
        }
        try (InputStream serviceAccount = new FileInputStream(credentialsPath)) {
            return GoogleCredentials.fromStream(serviceAccount);
        }
    }
}
