package com.vistara.ads.common;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

@Configuration
public class WebMvcConfig implements WebMvcConfigurer {

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        Path uploadDir = Paths.get("uploads").toAbsolutePath().normalize();
        Path postersDir = Paths.get("uploads/advertiser_posters").toAbsolutePath().normalize();
        try {
            if (!Files.exists(uploadDir)) {
                Files.createDirectories(uploadDir);
            }
            if (!Files.exists(postersDir)) {
                Files.createDirectories(postersDir);
            }
        } catch (IOException ignored) {}

        registry.addResourceHandler("/uploads/advertiser_posters/**")
                .addResourceLocations(postersDir.toUri().toString());

        registry.addResourceHandler("/uploads/**")
                .addResourceLocations(uploadDir.toUri().toString());

        registry.addResourceHandler("/tag/**")
                .addResourceLocations("classpath:/static/tag/");
    }
}
