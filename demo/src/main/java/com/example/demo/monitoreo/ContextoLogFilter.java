package com.example.demo.monitoreo;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.UUID;

/**
 * Agrega a cada línea de log el usuario, la IP y un identificador de petición (MDC), y deja
 * constancia de lo que importa para monitorear: respuestas 5xx (ERROR), accesos denegados (WARN)
 * y peticiones lentas (WARN). No registra contraseñas ni el contenido de los formularios.
 */
@Component
public class ContextoLogFilter extends OncePerRequestFilter {
    private static final Logger log = LoggerFactory.getLogger(ContextoLogFilter.class);

    /** Una petición que tarda más que esto se registra como lenta. */
    static final long UMBRAL_LENTA_MS = 1500;

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String ruta = request.getRequestURI();
        return ruta.startsWith("/css/") || ruta.startsWith("/js/") || ruta.startsWith("/img/")
                || ruta.startsWith("/actuator/health") || ruta.equals("/favicon.ico");
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        long inicio = System.nanoTime();
        MDC.put("req", UUID.randomUUID().toString().substring(0, 8));
        MDC.put("ip", request.getRemoteAddr());
        MDC.put("usuario", usuarioActual());
        try {
            chain.doFilter(request, response);
        } finally {
            long ms = (System.nanoTime() - inicio) / 1_000_000;
            registrar(request, response.getStatus(), ms);
            MDC.remove("req");
            MDC.remove("ip");
            MDC.remove("usuario");
        }
    }

    private void registrar(HttpServletRequest request, int estado, long ms) {
        String metodo = request.getMethod();
        String ruta = request.getRequestURI();
        if (estado >= 500) {
            log.error("peticion_fallida metodo={} ruta={} estado={} ms={}", metodo, ruta, estado, ms);
        } else if (estado == 401 || estado == 403) {
            log.warn("acceso_denegado metodo={} ruta={} estado={} ms={}", metodo, ruta, estado, ms);
        } else if (ms > UMBRAL_LENTA_MS) {
            log.warn("peticion_lenta metodo={} ruta={} estado={} ms={}", metodo, ruta, estado, ms);
        } else if (log.isDebugEnabled()) {
            log.debug("peticion metodo={} ruta={} estado={} ms={}", metodo, ruta, estado, ms);
        }
    }

    private static String usuarioActual() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !auth.isAuthenticated() || "anonymousUser".equals(auth.getPrincipal())) {
            return "anonimo";
        }
        return auth.getName();
    }
}
