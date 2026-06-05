package com.appdoggaebi.megaliferootback.fc.config;

import io.codef.api.EasyCodef;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;

@Configuration
@EnableConfigurationProperties({
        FcCodefProperties.class,
        FcCryptoProperties.class,
        FcGeminiProperties.class,
        FcMapsProperties.class,
        FcOpenWeatherProperties.class,
        FcTossProperties.class,
})
@EnableScheduling
public class FcConfig {

    /**
     * CODEF 공식 SDK — NHIS 다건요청 묶음 동작 보장용.
     * 베타 환경은 DEMO 모드 사용 (production 키는 별도 등록 필요).
     */
    @Bean
    public EasyCodef easyCodef(FcCodefProperties props) {
        EasyCodef codef = new EasyCodef();
        codef.setPublicKey(props.getPublicKey());
        codef.setClientInfoForDemo(props.getClientId(), props.getClientSecret());
        return codef;
    }
}
