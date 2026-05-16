package com.appdoggaebi.megaliferootback;

import com.appdoggaebi.megaliferootback.config.NcpSensProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

@EnableJpaAuditing
@EnableConfigurationProperties({ NcpSensProperties.class })
@SpringBootApplication
public class MegalifeRootApplication {

    public static void main(String[] args) {
        SpringApplication.run(MegalifeRootApplication.class, args);
    }

}
