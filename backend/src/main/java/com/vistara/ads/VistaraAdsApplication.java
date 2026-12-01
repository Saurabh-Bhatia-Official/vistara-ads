package com.vistara.ads;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class VistaraAdsApplication {
    public static void main(String[] args) {
        SpringApplication.run(VistaraAdsApplication.class, args);
    }
}
