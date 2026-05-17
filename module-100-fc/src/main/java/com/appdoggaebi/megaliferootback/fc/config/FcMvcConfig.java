package com.appdoggaebi.megaliferootback.fc.config;

import com.appdoggaebi.megaliferootback.fc.security.CurrentEmployeeCodeResolver;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUserResolver;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.List;

@Configuration
@RequiredArgsConstructor
public class FcMvcConfig implements WebMvcConfigurer {

    private final CurrentFcUserResolver currentFcUserResolver;
    private final CurrentEmployeeCodeResolver currentEmployeeCodeResolver;

    @Override
    public void addArgumentResolvers(List<HandlerMethodArgumentResolver> resolvers) {
        resolvers.add(currentFcUserResolver);
        resolvers.add(currentEmployeeCodeResolver);
    }
}
