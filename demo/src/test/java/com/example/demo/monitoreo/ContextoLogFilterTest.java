package com.example.demo.monitoreo;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.slf4j.MDC;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ContextoLogFilterTest {
    private final ContextoLogFilter filtro = new ContextoLogFilter();

    @AfterEach
    void limpiar() {
        SecurityContextHolder.clearContext();
        MDC.clear();
    }

    @Test
    void durantePeticionElLogConoceUsuarioIpYPeticion() throws Exception {
        SecurityContextHolder.getContext().setAuthentication(new UsernamePasswordAuthenticationToken(
                "maria", "x", List.of(new SimpleGrantedAuthority("ROLE_ADMIN"))));
        var peticion = new MockHttpServletRequest("GET", "/clientes");
        peticion.setRemoteAddr("10.0.0.7");
        String[] visto = new String[3];

        filtro.doFilter(peticion, new MockHttpServletResponse(), (rq, rs) -> {
            visto[0] = MDC.get("usuario");
            visto[1] = MDC.get("ip");
            visto[2] = MDC.get("req");
        });

        assertEquals("maria", visto[0]);
        assertEquals("10.0.0.7", visto[1]);
        assertNotNull(visto[2]);
    }

    @Test
    void sinSesionElUsuarioEsAnonimo() throws Exception {
        String[] visto = new String[1];
        filtro.doFilter(new MockHttpServletRequest("GET", "/login"), new MockHttpServletResponse(),
                (rq, rs) -> visto[0] = MDC.get("usuario"));
        assertEquals("anonimo", visto[0]);
    }

    @Test
    void alTerminarSeLimpiaElContexto() throws Exception {
        filtro.doFilter(new MockHttpServletRequest("GET", "/clientes"), new MockHttpServletResponse(), (rq, rs) -> { });
        assertNull(MDC.get("usuario"));
        assertNull(MDC.get("ip"));
        assertNull(MDC.get("req"));
    }

    @Test
    void noFiltraArchivosEstaticosNiElHealthCheck() {
        assertTrue(filtro.shouldNotFilter(new MockHttpServletRequest("GET", "/css/gestion.css")));
        assertTrue(filtro.shouldNotFilter(new MockHttpServletRequest("GET", "/actuator/health")));
        assertFalse(filtro.shouldNotFilter(new MockHttpServletRequest("GET", "/clientes")));
    }
}
