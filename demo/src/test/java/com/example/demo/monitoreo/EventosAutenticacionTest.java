package com.example.demo.monitoreo;

import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.authentication.event.AuthenticationFailureBadCredentialsEvent;
import org.springframework.security.authentication.event.AuthenticationSuccessEvent;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;

class EventosAutenticacionTest {

    @SuppressWarnings("unchecked")
    private static ObjectProvider<MeterRegistry> proveedor(MeterRegistry registro) {
        ObjectProvider<MeterRegistry> proveedor = Mockito.mock(ObjectProvider.class);
        Mockito.when(proveedor.getIfAvailable()).thenReturn(registro);
        return proveedor;
    }

    @Test
    void cuentaLosInicioDeSesionExitososYFallidos() {
        MeterRegistry registro = new SimpleMeterRegistry();
        EventosAutenticacion eventos = new EventosAutenticacion(proveedor(registro));
        var token = new UsernamePasswordAuthenticationToken("ana", "no-se-registra");

        eventos.alIniciarSesion(new AuthenticationSuccessEvent(token));
        eventos.alFallarElInicio(new AuthenticationFailureBadCredentialsEvent(token, new BadCredentialsException("x")));
        eventos.alFallarElInicio(new AuthenticationFailureBadCredentialsEvent(token, new BadCredentialsException("x")));

        assertEquals(1.0, registro.get("telar.login.exitosos").counter().count());
        assertEquals(2.0, registro.get("telar.login.fallidos").counter().count());
    }

    @Test
    void funcionaSinRegistroDeMetricas() {
        EventosAutenticacion eventos = new EventosAutenticacion(proveedor(null));
        var token = new UsernamePasswordAuthenticationToken("ana", "x");
        assertDoesNotThrow(() -> eventos.alIniciarSesion(new AuthenticationSuccessEvent(token)));
    }

    @Test
    void limpiarImpideFalsificarLineasDelLog() {
        String limpio = EventosAutenticacion.limpiar("ana\nlogin_exitoso usuario=admin");
        assertFalse(limpio.contains("\n"));
        assertEquals("-", EventosAutenticacion.limpiar(null));
        assertEquals(60, EventosAutenticacion.limpiar("x".repeat(200)).length());
    }
}
