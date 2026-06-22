package com.appdoggaebi.megaliferootback.common.config.openApi;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {
    @Bean
    public OpenAPI megaLifeOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("MegaLife 대시보드 API 명세서")
                        .description("Swagger로 명세화된 API 문서입니다.")
                        .version("v0.0.1")
                );
    }
}
