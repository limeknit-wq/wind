package com.appdoggaebi.megaliferootback.fc.config;

import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUserResolver;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.List;

/**
 * FC 모듈의 Spring MVC 설정.
 *
 * - {@link CurrentFcUserResolver} 등록: @CurrentFcUser 파라미터 자동 주입
 */
@Configuration
@RequiredArgsConstructor
public class FcMvcConfig implements WebMvcConfigurer {

    private final CurrentFcUserResolver currentFcUserResolver;

    @Override
    public void addArgumentResolvers(List<HandlerMethodArgumentResolver> resolvers) {
        resolvers.add(currentFcUserResolver);
    }
}
