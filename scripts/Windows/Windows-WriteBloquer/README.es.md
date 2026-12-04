🌐 [Ingles](README.md) | [Español](README.es.md)

# Herramientas de protección contra escritura en Windows

Este repositorio contiene dos archivos del Registro de Windows (`.reg`)
para activar o desactivar la configuración de protección contra
escritura mediante la clave `StorageDevicePolicies`.

## Archivos incluidos

---

Archivo Función Valor

---

`bloquer.reg` Activa la protección `WriteProtect = 1`
contra escritura.

`grant_write_permission.reg` Desactiva la protección `WriteProtect = 0`
contra escritura.

---

## Funcionamiento

Ambos archivos modifican el siguiente valor del Registro de Windows:

```reg
HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\StorageDevicePolicies
```

- `WriteProtect = 1`: establece la protección contra escritura.
- `WriteProtect = 0`: desactiva esta configuración de protección
  contra escritura.

## Uso

1. Descarga los archivos `.reg` del repositorio.
2. Ejecuta `bloqueador.reg` para activar la protección contra escritura
    o `permitir_escritura.reg` para desactivarla.
3. Confirma la importación de los cambios cuando Windows lo solicite.
4. Si el cambio no se aplica inmediatamente, vuelve a conectar el
    dispositivo o reinicia el equipo.
5. Comprueba que el comportamiento del dispositivo es el esperado.

Puede ser necesario disponer de permisos de administrador para importar
los cambios en el Registro.

## Consideraciones importantes

- Estos archivos modifican una configuración del Registro de Windows;
  no proporcionan protección física contra escritura.
- El efecto de esta configuración puede depender de la versión de
  Windows, del tipo de dispositivo y de los controladores.
- No garantiza la protección contra escritura de todos los discos o
  dispositivos de almacenamiento.
- No sustituye a un bloqueador de escritura por hardware ni a los
  procedimientos adecuados de informática forense.
- Es recomendable realizar una copia de seguridad antes de modificar
  el Registro.
- Utiliza los archivos únicamente en equipos y dispositivos que sean
  de tu propiedad o cuya administración estés autorizado a realizar.

## Finalidad

Estos archivos están destinados al aprendizaje y a pruebas controladas
relacionadas con Windows y la protección de dispositivos de
almacenamiento. En trabajos forenses reales, deben utilizarse
procedimientos adecuados y un bloqueador de escritura por hardware
cuando sea necesario.

## Aviso legal

El uso de estos archivos es responsabilidad del usuario. El autor no se
responsabiliza de pérdidas de datos, problemas de configuración o daños
derivados de su utilización.
