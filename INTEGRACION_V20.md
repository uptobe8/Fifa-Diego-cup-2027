# V20 · GameplayFootball original — revisión experimental

La V19 se conserva. El cuarto modo abre el motor original de GameplayFootball, sin recrearlo. Código y recursos completos del commit 68159a2f0f96eec8ebba26ab7820130f36b922a7, referenciados como submódulo y descargados directamente en la construcción Docker. Licencia original incluida por el repositorio fuente.

**No desplegado ni validado en juego real.** GitHub Pages no ejecuta el motor C++ ni el servidor de escritorio. En un Linux con Docker, ejecutar:

```sh
docker build -t elite-football-v20 .
read -rs VNC_PASSWORD; export VNC_PASSWORD
docker run --rm -e VNC_PASSWORD -p 127.0.0.1:6080:6080 elite-football-v20
unset VNC_PASSWORD
```

La clave es de ocho caracteres aleatorios y pertenece únicamente a la sesión remota; no se ha reactivado la clave privada de V19. Para acceder desde iPhone hace falta proxy HTTPS autenticado con WebSocket y baja latencia. No exponer VNC directamente. Una sesión compartida; sin audio remoto ni récords sincronizados entre motores. Esta rama no sustituye main. La compilación y ejecución quedan pendientes de comprobar. 
