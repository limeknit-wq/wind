package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;

@Configuration
@EnableConfigurationProperties({
        FcCodefProperties.class,
        FcGeminiProperties.class,
        FcMapsProperties.class,
        FcTossProperties.class,
})
@EnableScheduling
public class FcConfig {
}
