package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * 주소 검색·지오코딩·경로 최적화에 사용하는 외부 API 키 모음.
 * 모든 키는 secrets-fc.yml(gitignored)에서 주입.
 */
@ConfigurationProperties(prefix = "fc.maps")
public class FcMapsProperties {

    private Juso juso = new Juso();
    private Kakao kakao = new Kakao();
    private Tmap tmap = new Tmap();

    public Juso getJuso() { return juso; }
    public void setJuso(Juso juso) { this.juso = juso; }

    public Kakao getKakao() { return kakao; }
    public void setKakao(Kakao kakao) { this.kakao = kakao; }

    public Tmap getTmap() { return tmap; }
    public void setTmap(Tmap tmap) { this.tmap = tmap; }

    public static class Juso {
        /** business.juso.go.kr 주소검색(addrLinkApi) confm key */
        private String confmKey;
        /** business.juso.go.kr 좌표검색(addrCoordApi) confm key — 별도 발급 */
        private String coordConfmKey;
        private String baseUrl = "https://business.juso.go.kr";

        public String getConfmKey() { return confmKey; }
        public void setConfmKey(String confmKey) { this.confmKey = confmKey; }

        public String getCoordConfmKey() { return coordConfmKey; }
        public void setCoordConfmKey(String coordConfmKey) { this.coordConfmKey = coordConfmKey; }

        public String getBaseUrl() { return baseUrl; }
        public void setBaseUrl(String baseUrl) { this.baseUrl = baseUrl; }
    }

    public static class Kakao {
        /** developers.kakao.com REST 키 (지오코딩용) */
        private String restApiKey;
        private String baseUrl = "https://dapi.kakao.com";

        public String getRestApiKey() { return restApiKey; }
        public void setRestApiKey(String restApiKey) { this.restApiKey = restApiKey; }

        public String getBaseUrl() { return baseUrl; }
        public void setBaseUrl(String baseUrl) { this.baseUrl = baseUrl; }
    }

    public static class Tmap {
        /** openapi.sk.com 앱 키 */
        private String appKey;
        private String baseUrl = "https://apis.openapi.sk.com";

        public String getAppKey() { return appKey; }
        public void setAppKey(String appKey) { this.appKey = appKey; }

        public String getBaseUrl() { return baseUrl; }
        public void setBaseUrl(String baseUrl) { this.baseUrl = baseUrl; }
    }
}
