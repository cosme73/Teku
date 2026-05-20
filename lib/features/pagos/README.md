# Módulo de Pagos (Sistema Escrow)

## Concepto

Sistema de retención de pagos que genera confianza:

1. Cliente paga a TEKU
2. TEKU retiene el dinero
3. Técnico completa el trabajo
4. Cliente marca "Trabajo Recibido Conforme"
5. TEKU libera el pago al técnico

## Métodos de Pago

- **Yape** - Deep linking
- **Plin** - Deep linking
- **Tarjeta** - (futuro: Culqi/Mercado Pago)

## Estados de Pago

- `retenido` - Pago recibido, pendiente de aprobación
- `liberado` - Pago transferido al técnico
- `reembolsado` - Devuelto al cliente (en caso de cancelación)

## Modelos

Ver `data/pago_model.dart`

## Seguridad

⚠️ **Importante**: 
- NUNCA almacenar datos de tarjetas
- Usar solo tokens de pasarelas de pago
- Validar transacciones con Firebase Functions
