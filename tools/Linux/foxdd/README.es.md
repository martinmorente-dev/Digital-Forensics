🌐 [Inglés](README.md) | [Español](README.es.md)

# FOXDD

**Herramienta de adquisición forense de discos y verificación mediante funciones hash**

FOXDD es una herramienta de informática forense digital desarrollada en Bash, diseñada para automatizar la adquisición forense de discos y la verificación de la integridad de imágenes mediante `dd` y algoritmos hash criptográficos.

Ofrece una interfaz basada en terminal con una estética de inspiración militar y táctica, tomando como referencia a FOXHOUND, de Metal Gear Solid.

## Características

- **Adquisición de discos:** Crea imágenes forenses de discos mediante `dd`.
- **Protección contra escritura del origen:** Aplica protección contra escritura por software al disco de origen y sus particiones mediante `blockdev --setro`.
- **Gestión del destino:** Identifica los discos de destino, muestra sus particiones y monta el sistema de archivos seleccionado.
- **Verificación mediante funciones hash:** Compatible con MD5, SHA-1 y SHA-256 (algoritmo predeterminado).
- **Compresión de imágenes:** Permite la compresión opcional mediante GZIP (`.dd.gz`).
- **Gestión de errores:** Utiliza `conv=noerror,sync` para continuar la lectura cuando se producen errores.
- **Supervisión del progreso:** Muestra el progreso de la adquisición mediante `dd`.
- **Informes de adquisición:** Genera un informe `.hash.txt` con los metadatos de la adquisición y los resultados de la verificación.
- **Comprobación de integridad de imágenes:** Compara una imagen forense existente con su disco de origen.
- **Interfaz táctica:** FOXDD incorpora una interfaz de terminal personalizada inspirada en FOXHOUND, con colores verde oliva militar, verde táctico, gris acero y rojo de alerta.

## Requisitos

FOXDD necesita:

- Un entorno Linux.
- Bash.
- Privilegios de administrador (root).

Deben estar disponibles los siguientes comandos:

- `dd`
- `blockdev`
- `lsblk`
- `mount` / `umount`
- `findmnt`
- `md5sum`
- `sha1sum`
- `sha256sum`
- `gzip`
- `awk`

También se utilizan otras utilidades estándar del sistema, como `mkdir`, `date`, `sync` y `xargs`.

## Instalación

Clona el repositorio o descarga el script:

```bash
git clone <repository-url>
cd digital-forensics/tools/FOXDD
```

Concede permisos de ejecución:

```bash
chmod +x foxdd.sh
```

## Uso

Ejecuta FOXDD con privilegios de administrador:

```bash
sudo ./foxdd.sh
```

### Menú principal

FOXDD ofrece dos operaciones principales:

```text
============================================================
   FOXDD
============================================================
                 FORENSIC DIVISION
               DISK ACQUISITION SYSTEM
------------------------------------------------------------

  [1] Nueva adquisición
  [2] Verificar imagen frente a disco
  [3] Salir

------------------------------------------------------------
  FOXDD >>
```

## 1. Nueva adquisición

Crea una imagen forense de un disco de origen y la almacena en el sistema de archivos de destino seleccionado.

La herramienta solicitará:

1. Disco de destino donde se almacenará la imagen forense.
2. Partición de destino que se montará, si está disponible.
3. Punto de montaje del destino.
4. Disco de origen que se desea adquirir.
5. Algoritmo hash (MD5, SHA-1 o SHA-256).
6. Si se desea activar la compresión GZIP.
7. Nombre de la imagen forense.
8. Tamaño de bloque para `dd` (predeterminado: 512 bytes).

### Proceso de adquisición

Durante la adquisición, FOXDD:

1. Identifica y valida el disco de destino.
2. Aplica permisos de lectura y escritura al dispositivo de destino mediante `blockdev --setrw`.
3. Monta el sistema de archivos de destino seleccionado.
4. Identifica y valida el disco de origen.
5. Aplica protección contra escritura por software al disco de origen y sus particiones mediante `blockdev --setro`.
6. Calcula el hash del disco de origen antes de la adquisición.
7. Crea la imagen forense mediante `dd`.
8. Comprime opcionalmente la imagen mediante GZIP.
9. Calcula el hash de la imagen obtenida.
10. Compara ambos hashes para verificar la integridad de la imagen.
11. Genera un informe de adquisición.

### Archivos generados

Sin compresión:

```text
evidence.dd
evidence.hash.txt
```

Con la compresión activada:

```text
evidence.dd.gz
evidence.hash.txt
```

## 2. Verificar imagen frente a disco

Esta opción permite verificar una imagen forense existente comparándola con su disco de origen.

FOXDD solicitará:

1. Ruta de la imagen forense.
2. Disco de origen con el que se desea comparar.
3. Algoritmo hash.

La herramienta calcula el hash de la imagen forense y del disco de origen, y posteriormente compara ambos valores.

Formatos de imagen compatibles:

- `.dd`
- `.dd.gz`

El resultado indica si ambos hashes coinciden.

## Informe de adquisición

Cada adquisición genera un informe `.hash.txt` que contiene:

- Fecha y hora de la adquisición.
- Nombre de usuario del examinador.
- Dispositivo de origen.
- Modelo y capacidad del dispositivo.
- Ubicación de la imagen.
- Estado de la compresión.
- Tamaño de bloque de `dd`.
- Algoritmo hash utilizado.
- Hash del disco original.
- Hash de la imagen generada.
- Resultado de la verificación.
- Estado de finalización de la adquisición.

## Detalles técnicos

### Adquisición de imágenes de disco

FOXDD utiliza `dd` para crear imágenes de disco bit a bit.

El comando de adquisición utiliza:

```bash
dd if="$ORIG_DEV" bs="$BS" conv=noerror,sync status=progress
```

Cuando la compresión está activada, la salida se canaliza mediante GZIP.

### Protección contra escritura

El disco de origen y sus particiones se configuran en modo de solo lectura mediante:

```bash
blockdev --setro
```

Esto proporciona protección contra escritura por software y ayuda a prevenir modificaciones accidentales durante la adquisición.

### Verificación mediante funciones hash

FOXDD admite tres algoritmos hash:

| Algoritmo | Uso                                 |
| --------- | ----------------------------------- |
| MD5       | Comparación básica de integridad    |
| SHA-1     | Comparación de integridad           |
| SHA-256   | Opción predeterminada y recomendada |

En las imágenes comprimidas, FOXDD calcula el hash del contenido de la imagen una vez descomprimido, antes de compararlo con el hash del disco original.

## Consideraciones importantes

- **Ejecución como root:** FOXDD necesita privilegios de administrador para acceder a dispositivos de bloques y gestionar puntos de montaje.
- **Protección del origen:** `blockdev --setro` proporciona protección contra escritura por software. No sustituye a un bloqueador de escritura físico especializado.
- **Selección del destino:** Comprueba que el sistema de archivos de destino dispone de espacio suficiente para almacenar la imagen forense.
- **Identificación de dispositivos:** Identifica cuidadosamente los discos de origen y destino antes de iniciar una adquisición.
- **Verificación hash:** La coincidencia de hashes confirma que el contenido de la imagen adquirida coincide con el contenido leído del dispositivo de origen. No demuestra por sí sola la autenticidad de las evidencias ni garantiza su cadena de custodia.
- **Errores de adquisición:** `conv=noerror,sync` permite que `dd` continúe después de encontrar errores de lectura. Sin embargo, si se producen errores, es importante revisar detenidamente el informe de adquisición y la salida del comando.
- **Tamaño de bloque:** El tamaño de bloque predeterminado es de 512 bytes. Modificarlo puede afectar al tratamiento de los errores de lectura y a la comparación de la imagen resultante con el dispositivo de origen.

## Aviso legal

FOXDD está destinada a actividades educativas, de investigación e investigaciones profesionales autorizadas en el ámbito de la informática forense digital.

Asegúrate siempre de disponer de la autorización necesaria antes de adquirir o analizar dispositivos de almacenamiento.

El autor no asume ninguna responsabilidad por la pérdida de datos o el uso no autorizado derivados de una utilización inadecuada de la herramienta.

## Autor

**martinmorente-dev alias XOF**
