package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Configuration
@EnableConfigurationProperties({
        FcCodefProperties.class,
        FcGeminiProperties.class,
        FcMapsProperties.class,
        FcTossProperties.class,
})
public class FcConfig {
}
