package com.appdoggaebi.megaliferootback.fc.config;

import com.popbill.api.FaxService;
import com.popbill.api.fax.FaxServiceImp;
import io.codef.api.EasyCodef;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;

@Configuration
@EnableConfigurationProperties({
        FcBizmsgProperties.class,
        FcCodefProperties.class,
        FcCryptoProperties.class,
        FcGeminiProperties.class,
        FcMapsProperties.class,
        FcOpenWeatherProperties.class,
        FcPopbillProperties.class,
        FcSurveyProperties.class,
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

    /**
     * 팝빌 공식 SDK — kr.co.linkhub:popbill-sdk.
     *
     * <p>키 미설정 시에도 빈은 생성 (PopbillFaxClient 가 호출 시점에 키 검증).
     * 운영 전환 시 `fc.popbill.test=false` + 발신팩스번호 사전 등록.
     */
    @Bean
    public FaxService popbillFaxService(FcPopbillProperties props) {
        FaxServiceImp service = new FaxServiceImp();
        if (props.getLinkId() != null) service.setLinkID(props.getLinkId());
        if (props.getSecretKey() != null) service.setSecretKey(props.getSecretKey());
        service.setTest(props.isTest());
        return service;
    }
}
