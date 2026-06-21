package com.appdoggaebi.megaliferootback.fc.config;

import com.appdoggaebi.megaliferootback.fc.security.CurrentEmployeeCodeResolver;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUserResolver;
import com.appdoggaebi.megaliferootback.fc.security.FcSubscriptionInterceptor;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.List;

@Configuration
@RequiredArgsConstructor
public class FcMvcConfig implements WebMvcConfigurer {

    private final CurrentFcUserResolver currentFcUserResolver;
    private final CurrentEmployeeCodeResolver currentEmployeeCodeResolver;
    private final FcSubscriptionInterceptor fcSubscriptionInterceptor;

    @Override
    public void addArgumentResolvers(List<HandlerMethodArgumentResolver> resolvers) {
        resolvers.add(currentFcUserResolver);
        resolvers.add(currentEmployeeCodeResolver);
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        // @RequiresSubscription 핸들러만 실제 차단 (인터셉터 내부에서 어노테이션 확인)
        registry.addInterceptor(fcSubscriptionInterceptor).addPathPatterns("/api/v1/fc/**");
    }
}
