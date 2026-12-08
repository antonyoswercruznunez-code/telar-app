package com.example.demo.monitoreo;

import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.context.event.EventListener;
import org.springframework.security.authentication.event.AuthenticationFailureBadCredentialsEvent;
import org.springframework.security.authentication.event.AuthenticationSuccessEvent;
import org.springframework.stereotype.Component;

/**
 * Registra los inicios de sesión y cuenta los exitosos y los fallidos (métricas
 * {@code telar.login.exitosos} y {@code telar.login.fallidos} en /actuator/metrics).
 * Una ráfaga de fallidos es la señal más clara de un intento de acceso indebido.
 */
@Component
public class EventosAutenticacion {
    private static final Logger log = LoggerFactory.getLogger(EventosAutenticacion.class);

    private final Counter exitosos;
    private final Counter fallidos;

    public EventosAutenticacion(ObjectProvider<MeterRegistry> registros) {
        MeterRegistry registro = registros.getIfAvailable();
        this.exitosos = registro == null ? null : Counter.builder("telar.login.exitosos")
                .description("Inicios de sesión correctos").register(registro);
        this.fallidos = registro == null ? null : Counter.builder("telar.login.fallidos")
                .description("Inicios de sesión con credenciales incorrectas").register(registro);
    }

    @EventListener
    public void alIniciarSesion(AuthenticationSuccessEvent evento) {
        if (exitosos != null) {
            exitosos.increment();
        }
        log.info("login_exitoso usuario={}", limpiar(evento.getAuthentication().getName()));
    }

    @EventListener
    public void alFallarElInicio(AuthenticationFailureBadCredentialsEvent evento) {
        if (fallidos != null) {
            fallidos.increment();
        }
        log.warn("login_fallido usuario={}", limpiar(evento.getAuthentication().getName()));
    }

    /** Evita que quien escribe un usuario con saltos de línea falsifique entradas del log. */
    static String limpiar(String texto) {
        if (texto == null) {
            return "-";
        }
        String limpio = texto.replaceAll("[\\r\\n\\t]", "_");
        return limpio.length() > 60 ? limpio.substring(0, 60) : limpio;
    }
}
