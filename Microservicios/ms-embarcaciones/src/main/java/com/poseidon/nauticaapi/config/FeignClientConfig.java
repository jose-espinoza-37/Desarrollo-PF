package com.poseidon.nauticaapi.config;

import feign.RequestInterceptor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/** Las llamadas Feign entre microservicios se marcan como internas al sistema. */
@Configuration
public class FeignClientConfig {

    @Bean
    public RequestInterceptor requestInterceptor() {
        return requestTemplate -> requestTemplate.header("X-Gateway-Request", "true");
    }
}
