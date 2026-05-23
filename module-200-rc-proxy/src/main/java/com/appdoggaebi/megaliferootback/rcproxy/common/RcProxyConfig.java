package com.appdoggaebi.megaliferootback.rcproxy.common;

import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Configuration
@EnableConfigurationProperties({
        RootCommonProperties.class,
})
public class RcProxyConfig {
}
