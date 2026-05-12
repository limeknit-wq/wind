package com.appdoggaebi.megaliferootback.fc.config;

import com.appdoggaebi.megaliferootback.fc.auth.CurrentEmployeeCodeResolver;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.List;

@Configuration
public class FcWebMvcConfig implements WebMvcConfigurer {

    private final CurrentEmployeeCodeResolver currentEmployeeCodeResolver;

    public FcWebMvcConfig(CurrentEmployeeCodeResolver currentEmployeeCodeResolver) {
        this.currentEmployeeCodeResolver = currentEmployeeCodeResolver;
    }

    @Override
    public void addArgumentResolvers(List<HandlerMethodArgumentResolver> resolvers) {
        resolvers.add(currentEmployeeCodeResolver);
    }
}
