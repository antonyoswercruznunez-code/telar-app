package com.example.demo.seguridad;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Import;
import org.springframework.mock.web.MockServletContext;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.provisioning.InMemoryUserDetailsManager;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.context.support.AnnotationConfigWebApplicationContext;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** Prueba de seguridad (monitoreo): quién puede ver la salud, las métricas y la información de la aplicación. */
class ActuatorSeguridadTest {
    private AnnotationConfigWebApplicationContext contexto;
    private MockMvc mvc;

    @BeforeEach
    void preparar() {
        contexto = new AnnotationConfigWebApplicationContext();
        contexto.setServletContext(new MockServletContext());
        contexto.register(Config.class);
        contexto.refresh();
        mvc = MockMvcBuilders.webAppContextSetup(contexto).apply(springSecurity()).build();
    }

    @AfterEach
    void cerrar() { contexto.close(); }

    @Test
    void saludEsPublicaParaElHealthCheck() throws Exception {
        mvc.perform(get("/actuator/health")).andExpect(status().isOk());
    }

    @Test
    void metricasExigenIniciarSesion() throws Exception {
        mvc.perform(get("/actuator/metrics")).andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/login"));
    }

    @Test
    void vendedorNoVeMetricas() throws Exception {
        mvc.perform(get("/actuator/metrics").with(user("vendedor").roles("VENDEDOR")))
                .andExpect(status().isForbidden());
    }

    @Test
    void vendedorNoVeInformacionDeLaAplicacion() throws Exception {
        mvc.perform(get("/actuator/info").with(user("vendedor").roles("VENDEDOR")))
                .andExpect(status().isForbidden());
    }

    @Test
    void administradorVeMetricas() throws Exception {
        mvc.perform(get("/actuator/metrics").with(user("admin").roles("ADMIN")))
                .andExpect(status().isOk());
    }

    @Configuration
    @EnableWebSecurity
    @EnableWebMvc
    @Import(SeguridadConfig.class)
    static class Config {
        @Bean UserDetailsService usuarios() { return new InMemoryUserDetailsManager(); }
        @Bean Endpoints endpoints() { return new Endpoints(); }
    }

    @RestController
    static class Endpoints {
        @GetMapping({"/actuator/health", "/actuator/metrics", "/actuator/info"})
        String consultar() { return "ok"; }
    }
}
