/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: QUITO - Datos iniciales (catálogo real de la tienda)*/
/* Orden de padres a hijos: EMPRESA -> PROVINCIA -> CIUDAD ->    */
/* SUCURSAL -> TRANSACCION -> CATEGORIA -> PRODUCTO ->           */
/* PRODUCTO_TALLA -> PRODUCTO_IMAGEN, y después el fragmento     */
/* Quito: BODEGA -> PROD_BODGA -> KARDEX (INGRESO inicial).      */
/* El stock de cada talla se repartió: 40 % Quicentro, 30 % El   */
/* Recreo y el resto Mall del Sol (archivo 08, en Guayaquil).    */
/*==============================================================*/

set search_path = QUITO, public;
BEGIN;

--EMPRESA
INSERT INTO empresa VALUES ('1793214567001','ATHLETIX S.A.','Av. Naciones Unidas y Av. 6 de Diciembre, Quito','0223456789','contacto@athletix.ec','GEOVANNY MOROCHO',0.15);

--PROVINCIA
INSERT INTO provincia VALUES ('17','PICHINCHA');
INSERT INTO provincia VALUES ('09','GUAYAS');

--CIUDAD
INSERT INTO ciudad VALUES ('UIO','17','QUITO');
INSERT INTO ciudad VALUES ('GYE','09','GUAYAQUIL');

--SUCURSAL
INSERT INTO sucursal VALUES ('SUC001','1793214567001','UIO','ATHLETIX Quicentro','Av. Naciones Unidas y Av. 6 de Diciembre, C.C. Quicentro Shopping','Lunes a domingo, 10:00 a 21:00','10:00:00','21:00:00');
INSERT INTO sucursal VALUES ('SUC002','1793214567001','UIO','ATHLETIX El Recreo','Av. Pedro Vicente Maldonado S11-122, C.C. El Recreo','Lunes a domingo, 10:00 a 20:00','10:00:00','20:00:00');
INSERT INTO sucursal VALUES ('SUC003','1793214567001','GYE','ATHLETIX Mall del Sol','Av. Juan Tanca Marengo y Av. Joaquín Orrantia, C.C. Mall del Sol','Lunes a domingo, 10:00 a 21:00','10:00:00','21:00:00');

--TRANSACCION
INSERT INTO transaccion VALUES ('VENTA','Venta de producto en la sucursal','S');
INSERT INTO transaccion VALUES ('CANCELACION','Pedido cancelado, el producto regresa a la bodega','E');
INSERT INTO transaccion VALUES ('INGRESO','Ingreso de mercadería a la bodega','E');
INSERT INTO transaccion VALUES ('AJUSTE ENTRADA','Ajuste de inventario que suma unidades','E');
INSERT INTO transaccion VALUES ('AJUSTE SALIDA','Ajuste de inventario que resta unidades','S');

--CATEGORIA
INSERT INTO categoria VALUES ('C001','CALZADO DEPORTIVO');
INSERT INTO categoria VALUES ('C002','TECNOLOGÍA E IMPLEMENTOS');
INSERT INTO categoria VALUES ('C003','EQUIPO DE ENTRENAMIENTO');

COMMIT;

BEGIN;

--PRODUCTO
INSERT INTO producto VALUES ('E01','C001','Nuevo Producto','Zapato casual para fiestas deportivas en la Politecnica y Central.','H',200,'S','S','S',NULL,NULL,NULL,2);
INSERT INTO producto VALUES ('LR','C001','Craft CTM Ultra Carbon 2','Zapatilla con placa de carbono y espuma CTM Ultra para rodajes largos a buen ritmo. Blanca con un diseño de pinceladas azules en la entresuela.','M',199,'S','S','S','Nuevo','Espuma CTM Ultra de alto volumen
Placa de carbono
Estable en distancias largas','Amortiguación: CTM Ultra
Placa: Carbono
Peso: ≈240 g
Desnivel (drop): 8 mm
Uso ideal: Rodajes largos rápidos
Color: Blanco y azul
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('OC','C001','Brooks Glycerin 21','Zapatilla de máxima amortiguación para rodajes largos y recuperación. La espuma DNA LOFT v3 es muy suave y la malla morada se ajusta con comodidad al pie.','M',164.9,'S','S','S',NULL,'Espuma DNA LOFT v3 de máxima suavidad
Ajuste cómodo y acolchado
Ideal para kilómetros largos','Amortiguación: DNA LOFT v3
Placa: Sin placa
Peso: ≈255 g
Desnivel (drop): 10 mm
Uso ideal: Rodajes largos
Color: Morado
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('SF','C001','ASICS Metaspeed Sky Paris','Zapatilla de competencia para corredores que alargan la zancada al subir el ritmo. Combina la espuma FF Turbo+ con una placa de carbono para un despegue rápido, en un azul intenso con entresuela de colores.','H',249.5,'S','S','S',NULL,'Espuma FF Turbo+ con placa de carbono
Diseñada para zancadas largas
Parte superior de malla ultraligera','Amortiguación: FF Turbo+
Placa: Carbono
Peso: ≈185 g
Desnivel (drop): 5 mm
Uso ideal: Competencia
Color: Azul
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('TN','C001','ASICS Novablast 4 Matcha','Zapatilla de entrenamiento diario con mucho rebote. La espuma FF Blast+ es suave y reactiva, ideal para rodajes y cambios de ritmo, y su color verde matcha la hace fácil de combinar.','H',139.9,'S','S','S',NULL,'Espuma FF Blast+ suave y reactiva
Suela con buen agarre en asfalto
Cómoda para rodajes diarios','Amortiguación: FF Blast+
Placa: Sin placa
Peso: ≈255 g
Desnivel (drop): 8 mm
Uso ideal: Entrenamiento diario
Color: Verde matcha
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('VX','C001','ASICS Metaspeed Edge Paris','Zapatilla de competencia para corredores de zancada corta y cadencia alta. La espuma FF Turbo+ y la placa de carbono devuelven energía en cada paso, y la parte superior roja con degradado naranja es ligera y ventilada.','H',239.9,'S','S','S','Nuevo','Espuma FF Turbo+ de alto retorno
Placa de carbono de largo completo
Pensada para 10K, media maratón y maratón','Amortiguación: FF Turbo+
Placa: Carbono
Peso: ≈190 g
Desnivel (drop): 5 mm
Uso ideal: Competencia
Color: Rojo y naranja
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH01','C001','Adidas Adizero Boston 12 Lucid Lemon','Zapatilla rápida para series, tempos y rodajes largos. La espuma Lightstrike Pro y las varillas EnergyRods dan una pisada firme y veloz, en un amarillo limón que se ve en cualquier ruta.','H',164,'S','S','S',NULL,'Espuma Lightstrike Pro en el antepié
Varillas EnergyRods para la transición
Versátil entre el entrenamiento y la carrera','Amortiguación: Lightstrike Pro y Lightstrike 2.0
Placa: Varillas EnergyRods
Peso: ≈265 g
Desnivel (drop): 6.5 mm
Uso ideal: Series y tempos
Color: Amarillo limón
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH02','C001','Adidas Adizero Adios Pro 4','Zapatilla de maratón con espuma Lightstrike Pro y varillas de carbono EnergyRods. Su suela en forma de balancín ayuda a mantener el ritmo en los últimos kilómetros. Color rojo coral.','H',245,'S','S','S',NULL,'Varillas de carbono EnergyRods
Espuma Lightstrike Pro de alto rendimiento
Geometría en balancín para ritmos sostenidos','Amortiguación: Lightstrike Pro
Placa: Varillas de carbono
Peso: ≈200 g
Desnivel (drop): 6 mm
Uso ideal: Maratón
Color: Rojo coral
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH03','C001','Brooks Ghost 16','Zapatilla neutra y cómoda para el día a día. La espuma DNA LOFT v3 amortigua sin perder estabilidad y la malla azul marino se ajusta bien al pie en distancias medias y largas.','H',139.5,'S','S','S',NULL,'Espuma DNA LOFT v3 suave
Transiciones fluidas del talón a la punta
Ideal para empezar a correr','Amortiguación: DNA LOFT v3
Placa: Sin placa
Peso: ≈269 g
Desnivel (drop): 12 mm
Uso ideal: Entrenamiento diario
Color: Azul marino
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH04','C001','HOKA Mach 6','Zapatilla ligera y reactiva para entrenamientos de ritmo. La espuma de EVA supercrítica rebota en cada pisada y su forma de balancín facilita la transición. Colores coral y amarillo.','H',148.75,'S','S','S',NULL,'Espuma de EVA supercrítica
Forma de balancín para rodar mejor
Ligera para ritmos rápidos','Amortiguación: EVA supercrítica
Placa: Sin placa
Peso: ≈232 g
Desnivel (drop): 5 mm
Uso ideal: Ritmo y tempos
Color: Coral y amarillo
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH05','C001','Mizuno Wave Rebellion Pro 2','Zapatilla de competencia con espuma Mizuno Enerzy Lite+ y placa de carbono. Su talón recortado y su suela curva empujan hacia adelante. Amarillo neón con entresuela azul.','H',229,'S','S','S',NULL,'Espuma Enerzy Lite+ de alto retorno
Placa de carbono
Talón recortado que impulsa la zancada','Amortiguación: Enerzy Lite+
Placa: Carbono
Peso: ≈225 g
Desnivel (drop): 8 mm
Uso ideal: Competencia
Color: Amarillo neón y azul
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH06','C001','New Balance FuelCell SuperComp Elite v4','Zapatilla de maratón con espuma FuelCell de alto rebote y placa de carbono Energy Arc. Blanca con detalles azul y lima, muy ligera para competir a ritmo alto.','H',259.9,'S','S','S',NULL,'Espuma FuelCell de alto rebote
Placa de carbono Energy Arc
Parte superior ligera y ventilada','Amortiguación: FuelCell
Placa: Carbono
Peso: ≈210 g
Desnivel (drop): 4 mm
Uso ideal: Maratón
Color: Blanco, azul y lima
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH07','C001','Nike Alphafly 3','Zapatilla de maratón con espuma ZoomX, unidades Air Zoom en el antepié y placa de carbono Flyplate. Blanca con naranja, pensada para los ritmos más exigentes.','H',289,'S','S','S',NULL,'Espuma ZoomX con unidades Air Zoom
Placa de carbono Flyplate
Malla Atomknit ligera y transpirable','Amortiguación: ZoomX y Air Zoom
Placa: Carbono Flyplate
Peso: ≈218 g
Desnivel (drop): 8 mm
Uso ideal: Maratón
Color: Blanco y naranja
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH08','C001','Nike Vaporfly 3','Zapatilla de carrera rápida con espuma ZoomX y placa de carbono Flyplate. Muy ligera y reactiva para 5K, 10K y maratón, en verde neón.','H',259,'S','S','S',NULL,'Espuma ZoomX muy ligera
Placa de carbono Flyplate
Malla Flyknit transpirable','Amortiguación: ZoomX
Placa: Carbono Flyplate
Peso: ≈196 g
Desnivel (drop): 8 mm
Uso ideal: Competencia
Color: Verde neón
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH09','C001','On Cloudboom Echo 3','Zapatilla de maratón con espuma Helion HF y la placa Speedboard de carbono. Blanca con detalles negros, combina amortiguación alta y un despegue rápido.','H',274.9,'S','S','S',NULL,'Espuma Helion HF de alto rendimiento
Speedboard de carbono
Suela CloudTec para aterrizajes suaves','Amortiguación: Helion HF
Placa: Speedboard de carbono
Peso: ≈220 g
Desnivel (drop): 9 mm
Uso ideal: Maratón
Color: Blanco y negro
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH10','C001','Puma Deviate Nitro Elite 3','Zapatilla de competencia con espuma Nitro Elite y placa de carbono PWRPLATE. Su degradado de amarillo neón a azul intenso la hace inconfundible en la línea de salida.','H',234.5,'S','S','S',NULL,'Espuma Nitro Elite de alto retorno
Placa de carbono PWRPLATE
Suela PUMAGRIP con buen agarre','Amortiguación: Nitro Elite
Placa: Carbono PWRPLATE
Peso: ≈215 g
Desnivel (drop): 8 mm
Uso ideal: Competencia
Color: Amarillo neón y azul
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH11','C001','Saucony Endorphin Speed 4','Zapatilla versátil para entrenamientos rápidos y carreras. La espuma PWRRUN PB y la placa de nylon dan rebote sin perder control. Turquesa con detalles naranjas.','H',169.9,'S','S','S','Nuevo','Espuma PWRRUN PB ligera
Placa de nylon flexible
Geometría SPEEDROLL que impulsa la pisada','Amortiguación: PWRRUN PB
Placa: Nylon
Peso: ≈231 g
Desnivel (drop): 8 mm
Uso ideal: Series y carreras
Color: Turquesa y naranja
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH12','C001','Under Armour Flow Velociti Elite','Zapatilla de competencia sin suela de goma: la espuma UA Flow agarra directo en el asfalto y la placa de carbono da impulso. Blanca con degradado fucsia.','H',219,'S','S','S','Nuevo','Espuma UA Flow sin suela de goma
Placa de carbono
Muy ligera para ritmos de carrera','Amortiguación: UA Flow
Placa: Carbono
Peso: ≈210 g
Desnivel (drop): 8 mm
Uso ideal: Competencia
Color: Blanco y fucsia
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH13','C001','Adidas Adizero Boston 12 Amarillo Solar','Zapatilla rápida para series y rodajes largos a buen ritmo. La espuma Lightstrike Pro y las varillas EnergyRods 2.0 dan una pisada firme y veloz, en amarillo solar con talón negro.','H',158,'S','S','S','Nuevo','Espuma Lightstrike Pro en el antepié
Varillas EnergyRods 2.0
Versátil entre el entrenamiento y la carrera','Amortiguación: Lightstrike Pro y Lightstrike 2.0
Placa: Varillas EnergyRods 2.0
Peso: ≈265 g
Desnivel (drop): 6.5 mm
Uso ideal: Series y tempos
Color: Amarillo solar y negro
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH14','C001','Salomon Trail Contagrip Verde Oliva','Zapatilla de trail para senderos de tierra y piedra. La suela Contagrip con tacos marcados agarra en terreno suelto y la puntera reforzada protege en las bajadas. Color verde oliva.','H',132.4,'S','S','S','Nuevo','Suela Contagrip con tacos de agarre
Puntera reforzada
Estable en terreno irregular','Amortiguación: Energy Foam
Placa: Sin placa
Peso: ≈300 g
Desnivel (drop): 8 mm
Uso ideal: Trail y montaña
Color: Verde oliva
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH15','C001','Mizuno Terrax Sendero Neón','Zapatilla de trail con suela de tacos verde neón para rutas de montaña. Su espuma Enerzy amortigua las bajadas y la malla gris carbón resiste el roce del camino.','H',127.8,'S','S','S','Nuevo','Suela de tacos para tierra y barro
Espuma Enerzy protectora
Malla resistente al roce','Amortiguación: Mizuno Enerzy
Placa: Sin placa
Peso: ≈305 g
Desnivel (drop): 10 mm
Uso ideal: Trail y montaña
Color: Gris carbón y verde neón
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH16','C001','Nike Pegasus 41 Gris','Zapatilla versátil para entrenar todos los días. La espuma ReactX y las unidades Air Zoom dan una pisada suave y con rebote, en un gris fácil de combinar.','H',139,'S','S','S','Nuevo','Espuma ReactX con Air Zoom
Malla transpirable
Ideal para el día a día','Amortiguación: ReactX y Air Zoom
Placa: Sin placa
Peso: ≈285 g
Desnivel (drop): 10 mm
Uso ideal: Entrenamiento diario
Color: Gris
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH17','C001','Mizuno Wave Rider 28','Zapatilla de running cómoda y estable gracias a la placa Wave, que reparte el impacto y da una transición fluida. Azul rey con detalles blancos.','H',134.6,'S','S','S','Nuevo','Placa Wave para mayor estabilidad
Espuma Mizuno Enerzy
Malla ligera y fresca','Amortiguación: Mizuno Enerzy
Placa: Placa Wave
Peso: ≈290 g
Desnivel (drop): 12 mm
Uso ideal: Entrenamiento diario
Color: Azul rey
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZH18','C001','Under Armour Infinite Elite Azul','Zapatilla cómoda para rodajes largos con espuma UA Flow, ligera y con buen agarre. Azul petróleo con logo plateado.','H',149.25,'S','S','S','Nuevo','Espuma UA Flow ligera
Buen agarre en asfalto
Cómoda para distancias largas','Amortiguación: UA Flow
Placa: Sin placa
Peso: ≈280 g
Desnivel (drop): 8 mm
Uso ideal: Rodajes largos
Color: Azul petróleo
Tallas: 39 – 45 (EU)',2);
INSERT INTO producto VALUES ('ZM01','C001','Diadora Atomo V7000','Zapatilla de entrenamiento con diseño italiano. Su espuma amortigua bien en rodajes diarios y la parte superior blanca con detalles azul marino y rojo da un estilo clásico.','M',149,'S','S','S',NULL,'Espuma de amortiguación equilibrada
Diseño italiano con detalles tricolor
Cómoda para entrenar a diario','Amortiguación: Espuma Diadora
Placa: Sin placa
Peso: ≈250 g
Desnivel (drop): 8 mm
Uso ideal: Entrenamiento diario
Color: Blanco, azul marino y rojo
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM02','C001','Karhu Fusion 4.0','Zapatilla finlandesa con tecnología Fulcrum, que guía la pisada del talón a la punta. Combina tonos crema, verde y naranja con una entresuela cómoda para el día a día.','M',138.5,'S','S','S',NULL,'Tecnología Fulcrum que guía la pisada
Espuma ligera y cómoda
Estilo clásico para entrenar o pasear','Amortiguación: Espuma Aero
Placa: Sin placa
Peso: ≈240 g
Desnivel (drop): 8 mm
Uso ideal: Entrenamiento diario
Color: Crema, verde y naranja
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM03','C001','Mizuno Wave Rebellion Flash 2','Zapatilla rápida para entrenamientos de ritmo con espuma Enerzy XP y placa de fibra de vidrio. Su degradado de morado a fucsia la hace muy llamativa.','M',154.9,'S','S','S',NULL,'Espuma Enerzy XP de alto rebote
Placa de fibra de vidrio
Talón recortado para una transición rápida','Amortiguación: Enerzy XP
Placa: Fibra de vidrio
Peso: ≈220 g
Desnivel (drop): 8 mm
Uso ideal: Ritmo y tempos
Color: Morado y fucsia
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM04','C001','Newton Distance 12','Zapatilla ligera con los tacos Action/Reaction en el antepié, que favorecen una pisada de media planta. Azul celeste con detalles amarillo neón.','M',149.5,'S','S','S',NULL,'Tacos Action/Reaction en el antepié
Drop bajo para una pisada natural
Muy ligera','Amortiguación: Action/Reaction
Placa: Sin placa
Peso: ≈205 g
Desnivel (drop): 3 mm
Uso ideal: Ritmo y técnica
Color: Celeste y amarillo neón
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM05','C001','On Cloudstrike Edición Especial','Zapatilla de edición especial con la suela CloudTec, cuyas cápsulas se comprimen al aterrizar y se vuelven firmes al despegar. Blanca con fucsia.','M',159,'S','S','S',NULL,'Suela CloudTec con cápsulas
Aterrizajes suaves y despegues firmes
Diseño de edición especial','Amortiguación: CloudTec
Placa: Sin placa
Peso: ≈250 g
Desnivel (drop): 9 mm
Uso ideal: Entrenamiento diario
Color: Blanco y fucsia
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM06','C001','Salomon Aero Glide 2','Zapatilla de asfalto con mucha amortiguación y forma de balancín. La espuma Energy Foam es suave y ligera, en celeste con detalles coral.','M',144.9,'S','S','S',NULL,'Espuma Energy Foam suave
Forma de balancín para rodar mejor
Ligera para su nivel de amortiguación','Amortiguación: Energy Foam
Placa: Sin placa
Peso: ≈215 g
Desnivel (drop): 10 mm
Uso ideal: Rodajes largos
Color: Celeste y coral
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM07','C001','Salomon S/LAB Phantasm 2','Zapatilla de competencia de la línea S/LAB con espuma Energy Surge y placa de carbono. Roja con talón blanco, pensada para batir marcas.','M',239.9,'S','S','S',NULL,'Espuma Energy Surge
Placa de carbono
Línea de competencia S/LAB','Amortiguación: Energy Surge
Placa: Carbono
Peso: ≈205 g
Desnivel (drop): 9 mm
Uso ideal: Competencia
Color: Rojo
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM08','C001','Skechers GOrun Speed Elite Hyper','Zapatilla de velocidad con espuma Hyper Burst Pro, muy ligera y reactiva. Su color coral neón la hace visible en cualquier entrenamiento.','M',179.5,'S','S','S',NULL,'Espuma Hyper Burst Pro
Muy ligera y reactiva
Ideal para series y carreras cortas','Amortiguación: Hyper Burst Pro
Placa: Placa de carbono
Peso: ≈190 g
Desnivel (drop): 8 mm
Uso ideal: Series y carreras
Color: Coral neón
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM09','C001','Topo Athletic Cyclone 2','Zapatilla ligera y rápida con espuma de PEBA y puntera ancha que deja mover los dedos. Verde menta con detalles coral.','M',139,'S','S','S',NULL,'Espuma de PEBA muy ligera
Puntera ancha y cómoda
Drop bajo para una pisada natural','Amortiguación: PEBA
Placa: Sin placa
Peso: ≈190 g
Desnivel (drop): 5 mm
Uso ideal: Ritmo y tempos
Color: Verde menta y coral
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM10','C001','Under Armour Infinite Elite Gris y Rosa','Zapatilla cómoda para rodajes largos con espuma UA HOVR+ que devuelve energía. Gris oscuro con entresuela rosa intenso.','M',152.75,'S','S','S',NULL,'Espuma UA HOVR+ con retorno de energía
Suela con buen agarre
Cómoda para distancias largas','Amortiguación: UA HOVR+
Placa: Sin placa
Peso: ≈230 g
Desnivel (drop): 8 mm
Uso ideal: Rodajes largos
Color: Gris y rosa
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM11','C001','Under Armour Velociti Wind 3','Zapatilla ligera y versátil para entrenar a diario y subir el ritmo. Amarillo limón con detalles grises que se ven en cualquier ruta.','M',129.9,'S','S','S','Nuevo','Espuma ligera y reactiva
Malla transpirable
Versátil para entrenar a diario','Amortiguación: Espuma UA Flow
Placa: Sin placa
Peso: ≈215 g
Desnivel (drop): 8 mm
Uso ideal: Entrenamiento diario
Color: Amarillo limón
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM12','C001','Topo Athletic Atmos','Zapatilla de máxima amortiguación con espuma ZipFoam y puntera ancha. Su color coral y la entresuela crema le dan un estilo cálido.','M',158,'S','S','S','Nuevo','Espuma ZipFoam de máxima amortiguación
Puntera ancha y cómoda
Ideal para rodajes largos','Amortiguación: ZipFoam
Placa: Sin placa
Peso: ≈250 g
Desnivel (drop): 5 mm
Uso ideal: Rodajes largos
Color: Coral y crema
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM13','C001','Altra Escalante 4','Zapatilla de drop cero y puntera ancha para una pisada natural. La espuma Altra EGO es flexible y la malla rosa es suave al tacto.','M',136.4,'S','S','S','Nuevo','Drop cero para una pisada natural
Puntera ancha FootShape
Espuma Altra EGO flexible','Amortiguación: Altra EGO
Placa: Sin placa
Peso: ≈210 g
Desnivel (drop): 0 mm
Uso ideal: Entrenamiento diario
Color: Rosa
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM14','C001','Nike Pegasus 41 Lila','Zapatilla versátil para entrenar todos los días. La espuma ReactX y las unidades Air Zoom dan una pisada suave y con rebote, en un lila suave.','M',137.5,'S','S','S','Nuevo','Espuma ReactX con Air Zoom
Malla transpirable
Ideal para el día a día','Amortiguación: ReactX y Air Zoom
Placa: Sin placa
Peso: ≈240 g
Desnivel (drop): 10 mm
Uso ideal: Entrenamiento diario
Color: Lila
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM15','C001','New Balance Fresh Foam X 1080 v14','Zapatilla de máxima comodidad. La espuma Fresh Foam X es muy suave y la malla rosa se adapta al pie en rodajes largos y en el día a día.','M',164.75,'S','S','S','Nuevo','Espuma Fresh Foam X muy suave
Malla de ingeniería que se adapta al pie
Ideal para rodajes largos','Amortiguación: Fresh Foam X
Placa: Sin placa
Peso: ≈250 g
Desnivel (drop): 6 mm
Uso ideal: Rodajes largos
Color: Rosa
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM16','C001','ASICS Gel-Kayano 31','Zapatilla de estabilidad para rodajes largos. La espuma FF Blast+ y el gel en el talón amortiguan cada pisada, y su soporte guía el pie. Rosa con detalles plateados.','M',159.9,'S','S','S','Nuevo','Espuma FF Blast+ con gel en el talón
Soporte para pisada pronadora
Ideal para rodajes largos','Amortiguación: FF Blast+ y PureGEL
Placa: Sin placa
Peso: ≈260 g
Desnivel (drop): 10 mm
Uso ideal: Estabilidad
Color: Rosa y plateado
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM17','C001','Saucony Ride 17','Zapatilla equilibrada para todo tipo de entrenamiento. La espuma PWRRUN+ es cómoda y duradera, en un coral intenso.','M',131.8,'S','S','S','Nuevo','Espuma PWRRUN+ cómoda
Malla transpirable
Versátil para entrenar a diario','Amortiguación: PWRRUN+
Placa: Sin placa
Peso: ≈240 g
Desnivel (drop): 8 mm
Uso ideal: Entrenamiento diario
Color: Coral
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('ZM18','C001','Adidas Adizero SL 2','Zapatilla ligera para ganar velocidad. Su espuma Lightstrike Pro en el antepié da respuesta y la malla verde menta es fresca y liviana.','M',122.4,'S','S','S','Nuevo','Espuma Lightstrike Pro en el antepié
Muy ligera
Para mejorar tu ritmo','Amortiguación: Lightstrike Pro y Lightstrike 2.0
Placa: Sin placa
Peso: ≈225 g
Desnivel (drop): 6.5 mm
Uso ideal: Velocidad
Color: Verde menta
Tallas: 36 – 40 (EU), con medias tallas',2);
INSERT INTO producto VALUES ('AU','C002','Reloj inteligente rosa de fitness','Reloj inteligente con pantalla redonda que mide pasos, pulso, calorías y sueño. Correa de silicona rosa con caja en oro rosa.','U',189,'S','N','S','Nuevo','Mide pasos, pulso y sueño
Pantalla AMOLED redonda
Correa de silicona cómoda','Pantalla: AMOLED redonda de 1.3"
Batería: Hasta 10 días
Mide: Pulso, pasos, calorías y sueño
Resistencia al agua: 5 ATM
Correa: Silicona, de 14 a 20 cm
Color: Rosa y oro rosa',2);
INSERT INTO producto VALUES ('CB','C002','Banda cardiaca Polar H10','Banda de pecho que mide la frecuencia cardiaca con la precisión de un electrocardiograma. Se conecta al reloj, al celular y a las máquinas del gimnasio.','U',89.9,'S','N','S',NULL,'Medición del pulso muy precisa
Conexión Bluetooth y ANT+
Correa cómoda y lavable','Mide: Frecuencia cardiaca (tipo ECG)
Batería: Hasta 400 h (pila CR2025)
Conexión: Bluetooth y ANT+
Resistencia: Al agua, 30 m
Ajuste: Correa de 65 a 93 cm
Color: Negro',2);
INSERT INTO producto VALUES ('HB','C002','Cinturón de hidratación morado','Cinturón para correr con dos botellas, bolsillo con cierre y malla transpirable. Morado con fucsia y detalles reflectivos.','U',31.5,'S','N','S',NULL,'Dos botellas incluidas
Bolsillo con cierre
Detalles reflectivos','Capacidad: 2 botellas de 300 ml
Bolsillo: Celular de hasta 6.7"
Ajuste: Cintura de 60 a 105 cm
Visibilidad: Detalles reflectivos
Material: Lycra y malla
Color: Morado y fucsia',2);
INSERT INTO producto VALUES ('PT','C002','Reloj GPS de running negro','Reloj deportivo con GPS para correr con datos en tiempo real: ritmo, frecuencia cardiaca, distancia y tiempo en una pantalla clara y fácil de leer bajo el sol.','U',249,'S','N','S',NULL,'GPS para medir ritmo y distancia
Pulso en la muñeca
Pantalla de alto contraste','Pantalla: AMOLED de 1.4"
Batería: Hasta 14 días (30 h con GPS)
GPS: Doble frecuencia
Mide: Ritmo, distancia y frecuencia cardiaca
Resistencia al agua: 5 ATM
Color: Negro',2);
INSERT INTO producto VALUES ('SA','C002','Audífonos de conducción ósea Shokz','Audífonos que transmiten el sonido por los pómulos y dejan los oídos libres, para escuchar música sin perder de vista el tráfico. Color gris glaciar, resistentes al sudor.','U',179.9,'S','N','S','Nuevo','Oídos libres para oír el entorno
Resistentes al sudor y la lluvia
Arco de titanio flexible','Tipo: Conducción ósea
Batería: Hasta 10 h
Conexión: Bluetooth 5.3
Resistencia: IP55
Peso: ≈29 g
Color: Gris glaciar',2);
INSERT INTO producto VALUES ('SP','C002','Sensor de potencia Stryd','Sensor que se engancha a los cordones y mide la potencia de carrera en vatios, además de cadencia, tiempo de contacto y oscilación. Ayuda a controlar el esfuerzo en cuestas y con viento.','U',219,'S','N','S',NULL,'Potencia de carrera en vatios
Se engancha a los cordones
Compatible con relojes deportivos','Mide: Potencia, cadencia y tiempo de contacto
Batería: Hasta 20 h, recargable
Conexión: Bluetooth y ANT+
Montaje: Clip en los cordones
Peso: ≈9 g
Color: Negro',2);
INSERT INTO producto VALUES ('TH02','C002','Audífonos deportivos Under Armour','Audífonos inalámbricos con ganchos de oreja que no se mueven al correr. Resistentes al sudor y con estuche de carga para varias sesiones.','U',129.5,'S','N','S',NULL,'Ganchos de oreja firmes
Resistentes al sudor
Estuche con carga extra','Tipo: Inalámbricos con gancho
Batería: Hasta 8 h (+24 h con el estuche)
Conexión: Bluetooth 5.3
Resistencia: IPX7
Incluye: Estuche de carga
Color: Negro y rojo',2);
INSERT INTO producto VALUES ('TH03','C002','Cinturón de hidratación negro y lima','Cinturón para correr con dos botellas, bolsillo para el celular y detalles reflectivos en verde lima. Se ajusta a la cintura sin rebotar.','U',32.9,'S','N','S',NULL,'Dos botellas incluidas
Bolsillo para celular y llaves
Detalles reflectivos','Capacidad: 2 botellas de 300 ml
Bolsillo: Celular de hasta 6.7"
Ajuste: Cintura de 65 a 110 cm
Visibilidad: Detalles reflectivos
Material: Lycra transpirable
Color: Negro y lima',2);
INSERT INTO producto VALUES ('TH05','C002','Gafas deportivas inteligentes con pantalla','Gafas para correr que muestran en el lente el ritmo, el pulso y la distancia, sin tener que mirar el reloj. Lente espejado que protege del sol.','U',279,'S','N','S',NULL,'Datos en el lente sin mirar el reloj
Lente espejado con protección UV
Montura ligera y firme','Pantalla: Proyección en el lente
Muestra: Ritmo, pulso y distancia
Batería: Hasta 10 h
Conexión: Bluetooth
Lente: Espejado con filtro UV400
Color: Negro y rojo',2);
INSERT INTO producto VALUES ('TH07','C002','Anillo inteligente Oura plateado','Anillo que mide el sueño, la frecuencia cardiaca y la recuperación sin necesidad de llevar un reloj. De titanio plateado, ligero y resistente al agua.','U',349,'S','N','S',NULL,'Mide sueño y recuperación
Titanio ligero y resistente
Batería de varios días','Mide: Sueño, pulso, temperatura y actividad
Batería: Hasta 7 días
Material: Titanio
Resistencia al agua: Hasta 100 m
Conexión: Bluetooth
Color: Plateado',2);
INSERT INTO producto VALUES ('TH08','C002','Plantillas inteligentes NURVV Run','Plantillas con sensores que analizan tu pisada: cadencia, zona de apoyo y equilibrio entre ambos pies. Te ayudan a mejorar la técnica y prevenir lesiones.','U',249,'S','N','S',NULL,'Sensores en toda la plantilla
Analiza la pisada y la cadencia
Consejos para mejorar la técnica','Mide: Pisada, cadencia y equilibrio
Sensores: 32 por plantilla
Batería: Hasta 5 h, recargable
Conexión: Bluetooth
Tallas: Recortables
Color: Negro y azul',2);
INSERT INTO producto VALUES ('TH09','C002','Cámara GoPro HERO12 Black','Cámara de acción resistente al agua que graba en 5.3K con estabilización. Ideal para grabar tus carreras, entrenamientos y aventuras.','U',389,'S','N','S',NULL,'Video 5.3K estabilizado
Resistente al agua
Incluye soporte de montaje','Video: Hasta 5.3K a 60 fps
Foto: 27 MP
Estabilización: HyperSmooth 6.0
Resistencia al agua: Hasta 10 m
Pantallas: Frontal y trasera
Color: Negro',2);
INSERT INTO producto VALUES ('TH10','C002','Localizador GPS Garmin inReach Mini 2','Comunicador satelital de bolsillo con botón SOS, mensajes y ubicación en tiempo real. Pensado para rutas de montaña y lugares sin señal de celular.','U',399.5,'S','N','S',NULL,'Botón SOS por satélite
Mensajes sin señal de celular
Compacto, con mosquetón','Función: Ubicación, mensajes y SOS
Red: Satélites Iridium
Batería: Hasta 14 días
Resistencia: IPX7
Peso: ≈100 g
Color: Negro y naranja',2);
INSERT INTO producto VALUES ('TH11','C002','Botella térmica inteligente negra','Botella de acero inoxidable que mantiene el agua fría y te recuerda beber con una luz LED azul en la tapa. Con asa para llevarla al gimnasio.','U',54.75,'S','N','S',NULL,'Recordatorio de hidratación con luz
Mantiene el agua fría por horas
Acero inoxidable','Capacidad: 600 ml
Material: Acero inoxidable
Temperatura: Frío hasta 24 h
Batería: Hasta 30 días, recargable
Tapa: Con luz LED y asa
Color: Negro',2);
INSERT INTO producto VALUES ('TH12','C002','Pistola de masaje negra','Pistola de masaje con cuatro cabezales y varias velocidades para relajar los músculos después de entrenar. Silenciosa y con batería recargable.','U',119,'S','N','S',NULL,'4 cabezales intercambiables
Varias velocidades
Motor silencioso','Cabezales: 4 incluidos
Velocidades: 5 niveles
Batería: Hasta 6 h, recargable
Ruido: Menos de 45 dB
Peso: ≈700 g
Color: Negro',2);
INSERT INTO producto VALUES ('TH14','C002','Linterna frontal LED negro y neón','Linterna de cabeza con tres luces LED para correr de noche o en la madrugada. Cinta ajustable con detalles reflectivos en verde neón.','U',34.5,'S','N','S',NULL,'Tres luces LED
Batería recargable por USB
Cinta ajustable y reflectiva','Luz: Hasta 400 lúmenes
Modos: Alto, medio, bajo y parpadeo
Batería: Hasta 8 h, recargable
Resistencia: IPX4
Peso: ≈80 g
Color: Negro y neón',2);
INSERT INTO producto VALUES ('TH15','C002','Rodillera inteligente con sensor','Rodillera con sensor de movimiento que registra la flexión de la rodilla al correr y saltar. Da soporte con bisagras laterales y se ajusta con velcro.','U',164,'S','N','S',NULL,'Sensor de movimiento de la rodilla
Bisagras laterales de soporte
Ajuste con velcro','Mide: Flexión y carga de la rodilla
Soporte: Bisagras laterales
Batería: Hasta 12 h, recargable
Conexión: Bluetooth
Talla: Ajustable
Color: Negro y azul',2);
INSERT INTO producto VALUES ('TM01','C002','Reloj COROS Pace 3','Reloj deportivo muy ligero con GPS de doble frecuencia y batería de larga duración. Correa de silicona gris perforada, cómoda para entrenar a diario.','U',229,'S','N','S',NULL,'GPS de doble frecuencia
Batería de larga duración
Muy ligero en la muñeca','Pantalla: Táctil de 1.2"
Batería: Hasta 24 días (38 h con GPS)
GPS: Doble frecuencia
Mide: Ritmo, distancia, pulso y sueño
Peso: ≈30 g
Color: Blanco y gris',2);
INSERT INTO producto VALUES ('TM02','C002','Secador de zapatillas con luz UV','Secador eléctrico que se coloca dentro de las zapatillas para secarlas con calor suave y eliminar olores con luz UV. Con control de tiempo.','U',46.8,'S','N','S',NULL,'Calor suave que no daña el calzado
Luz UV contra olores
Control con temporizador','Función: Secado y luz UV
Temporizador: 1, 2 o 3 horas
Temperatura: ≈50 °C
Alimentación: Enchufe de 110 V
Incluye: 2 secadores y control
Color: Blanco y gris',2);
INSERT INTO producto VALUES ('TM03','C002','Gafas deportivas rosas con lente espejado','Gafas para correr con lente espejado rosa que protege del sol y del viento. Montura ligera que no se mueve al correr.','U',68.5,'S','N','S',NULL,'Lente espejado con filtro UV400
Montura ligera
No se mueven al correr','Lente: Espejado con filtro UV400
Montura: Ligera y flexible
Peso: ≈28 g
Ventilación: Ranuras en el lente
Incluye: Funda de tela
Color: Rosa',2);
INSERT INTO producto VALUES ('TM07','C002','Anillo inteligente oro rosa','Anillo que mide el sueño, la frecuencia cardiaca y la recuperación después de entrenar. Acabado en oro rosa, ligero y resistente al agua.','U',299,'S','N','S',NULL,'Mide sueño y recuperación
Acabado en oro rosa
Batería de varios días','Mide: Sueño, pulso, temperatura y actividad
Batería: Hasta 7 días
Material: Titanio con acabado oro rosa
Resistencia al agua: Hasta 100 m
Conexión: Bluetooth
Color: Oro rosa',2);
INSERT INTO producto VALUES ('TM08','C002','Plantillas inteligentes rosas','Plantillas con sensores que registran la pisada, la cadencia y el equilibrio entre ambos pies. Superficie gris acolchada con bordes rosas.','U',189.9,'S','N','S',NULL,'Sensores de pisada
Superficie acolchada
Se conectan al celular','Mide: Pisada, cadencia y equilibrio
Batería: Hasta 6 h, recargable
Conexión: Bluetooth
Material: Espuma acolchada
Tallas: Recortables
Color: Gris y rosa',2);
INSERT INTO producto VALUES ('TM09','C002','Alarma personal de seguridad rosa','Alarma de bolsillo con sirena fuerte y luz LED para correr con más tranquilidad. Se lleva en las llaves o en la mochila con su mosquetón.','U',24.75,'S','N','S',NULL,'Sirena muy fuerte
Luz LED para la noche
Mosquetón para llaves o mochila','Sirena: 130 dB
Luz: LED blanca
Batería: Recargable por USB
Activación: Botón o correa
Peso: ≈40 g
Color: Rosa',2);
INSERT INTO producto VALUES ('TM10','C002','Botella inteligente rosa','Botella de acero inoxidable con indicador luminoso que te recuerda beber agua durante el día. Tapa con asa y acabado rosa mate.','U',49.6,'S','N','S',NULL,'Recordatorio luminoso para beber
Mantiene el agua fría
Acabado rosa mate','Capacidad: 500 ml
Material: Acero inoxidable
Temperatura: Frío hasta 24 h
Batería: Hasta 30 días, recargable
Tapa: Con indicador y asa
Color: Rosa',2);
INSERT INTO producto VALUES ('TM11','C002','Monitor portátil de calidad del aire','Medidor de bolsillo que muestra la calidad del aire antes de salir a correr: partículas PM2.5 y PM10, dióxido de carbono y compuestos orgánicos.','U',139,'S','N','S',NULL,'Mide PM2.5, PM10 y CO₂
Pantalla a color fácil de leer
Con correa para llevarlo','Mide: PM2.5, PM10, CO₂ y VOC
Pantalla: A color de 2.4"
Batería: Hasta 12 h, recargable
Conexión: Bluetooth
Peso: ≈120 g
Color: Negro y naranja',2);
INSERT INTO producto VALUES ('TM12','C002','Top deportivo rosa con sensor cardiaco','Top deportivo de soporte medio con sensor de frecuencia cardiaca integrado, sin necesidad de banda de pecho. Tela transpirable de secado rápido.','U',74.9,'S','N','S',NULL,'Sensor cardiaco integrado
Soporte medio
Tela de secado rápido','Mide: Frecuencia cardiaca
Soporte: Medio
Conexión: Bluetooth
Tela: Transpirable de secado rápido
Tallas: S, M y L
Color: Rosa',2);
INSERT INTO producto VALUES ('TM13','C002','Chaleco LED de alta visibilidad','Chaleco ligero con luces LED y bandas reflectivas para que te vean al correr de noche. Se ajusta con correas y se carga por USB.','U',39.8,'S','N','S',NULL,'Luces LED recargables
Bandas reflectivas
Ajuste con correas','Luz: LED con 3 modos
Batería: Hasta 8 h, recargable
Visibilidad: Hasta 500 m
Ajuste: Correas regulables
Peso: ≈150 g
Color: Negro y neón',2);
INSERT INTO producto VALUES ('TM14','C002','Secador de zapatillas con luz LED morada','Secador eléctrico con luz LED morada que seca y desinfecta las zapatillas después de entrenar. Control con botón de encendido y temporizador.','U',52.3,'S','N','S',NULL,'Seca y elimina olores
Luz LED desinfectante
Control con temporizador','Función: Secado y desinfección
Temporizador: 1, 2 o 3 horas
Temperatura: ≈50 °C
Alimentación: Enchufe de 110 V
Incluye: 2 secadores y control
Color: Negro y rosa',2);
INSERT INTO producto VALUES ('TM15','C002','Chaleco de hidratación coral','Chaleco ligero para correr con dos botellas blandas al frente y bolsillos para geles, celular y cortavientos. Se ajusta al pecho y no rebota en rutas largas.','U',89.6,'S','N','S',NULL,'Dos botellas blandas incluidas
Bolsillos al frente y en la espalda
Ajuste al pecho que no rebota','Capacidad: 2 botellas de 500 ml y 5 L de carga
Bolsillos: 6, con cierre y elásticos
Ajuste: Correas al pecho
Material: Malla transpirable
Peso: ≈250 g
Color: Coral',2);
INSERT INTO producto VALUES ('AT','C003','Kit de agilidad ProSet','Kit completo para entrenar velocidad, coordinación y cambios de dirección: escalera de agilidad, picas de slalom, conos y bolsa para llevarlo todo.','U',48.9,'S','N','S',NULL,'Escalera de agilidad de 12 peldaños
8 picas y 10 conos
Bolsa de transporte','Escalera: 6 m · 12 peldaños
Picas: 8 de 1.6 m
Conos: 10 unidades
Incluye: Bolsa ProSet
Uso ideal: Velocidad y coordinación
Color: Amarillo, naranja y negro',2);
INSERT INTO producto VALUES ('CM','C003','Balón Medicinal Núcleo Pro 10 kg','Balón medicinal de 10 kg con superficie texturizada que no se resbala. Ideal para lanzamientos, golpes al suelo y ejercicios de fuerza funcional.','U',58.3,'S','N','S',NULL,'10 kg de peso
Superficie texturizada antideslizante
Resistente a golpes y caídas','Peso: 10 kg
Diámetro: ≈28 cm
Superficie: Texturizada antideslizante
Material: Caucho reforzado
Uso ideal: Lanzamientos y fuerza funcional
Color: Negro',2);
INSERT INTO producto VALUES ('EN07','C003','Cajón pliométrico de espuma 3 en 1','Cajón de saltos de espuma firme con tres alturas según el lado en que lo pongas. Su cubierta acolchada protege las espinillas y no se resbala.','U',152,'S','N','S',NULL,'3 alturas en un solo cajón
Espuma firme y acolchada
Cubierta antideslizante con asa','Alturas: 50, 60 y 76 cm (20, 24 y 30 pulgadas)
Material: Espuma de alta densidad
Carga máxima: 150 kg
Superficie: Antideslizante
Uso ideal: Saltos y potencia
Color: Gris',2);
INSERT INTO producto VALUES ('EN08','C003','Tacos de salida para atletismo','Tacos de salida de aluminio con pedales ajustables en distancia e inclinación. Dan una base firme para salidas rápidas en pista.','U',184.5,'S','N','S',NULL,'Pedales ajustables
Riel de aluminio graduado
Clavos para pista sintética','Material: Aluminio
Ajuste: Distancia e inclinación
Pedales: Antideslizantes
Peso: ≈6 kg
Uso ideal: Salidas de velocidad
Color: Plateado y azul',2);
INSERT INTO producto VALUES ('EN09','C003','Sistema de Cronometraje Pro','Sistema de fotoceldas inalámbricas para medir tus tiempos en 30, 60 y 100 metros con precisión de milésimas. Viene en un maletín con trípodes y pantalla.','U',342.8,'S','N','S',NULL,'Precisión de milésimas
Fotoceldas inalámbricas con trípodes
Maletín de transporte','Precisión: 1/1000 s
Incluye: Fotoceldas, trípodes, pantalla y señales
Alcance: Hasta 100 m
Batería: Hasta 10 h
Uso ideal: Medir velocidad
Color: Negro y plateado',2);
INSERT INTO producto VALUES ('EN10','C003','Cinturón de resistencia para sprints','Cinturón acolchado con cuerda elástica y mosquetón para entrenar arranques y sprints con resistencia, solo o con un compañero.','U',39.9,'S','N','S',NULL,'Cinturón acolchado ajustable
Cuerda elástica con mosquetón
Para entrenar solo o en pareja','Cinturón: Ajustable de 65 a 120 cm
Cuerda: Elástica de 3 m
Resistencia: Media y alta
Material: Nylon y látex
Uso ideal: Aceleraciones y sprints
Color: Negro',2);
INSERT INTO producto VALUES ('EN11','C003','Cuerda de saltar Velocidad Pro','Cuerda de saltar de cable de acero con mangos de aluminio y rodamientos que giran muy rápido. Ideal para dobles saltos y cardio intenso.','U',19.4,'S','N','S',NULL,'Cable de acero recubierto
Mangos de aluminio con rodamientos
Largo ajustable','Cable: Acero recubierto
Largo: Hasta 3 m, ajustable
Mangos: Aluminio
Peso: ≈180 g
Uso ideal: Cardio y coordinación
Color: Rojo y plateado',2);
INSERT INTO producto VALUES ('EN12','C003','Rodillo de liberación miofascial Núcleo Pro','Rodillo de espuma con relieves para masajear los músculos después de entrenar. Ayuda a recuperar las piernas y mejorar la movilidad.','U',31.6,'S','N','S',NULL,'Relieves de distinta firmeza
Núcleo rígido que no se deforma
Liviano y fácil de llevar','Medida: 33 × 14 cm
Material: EVA sobre núcleo rígido
Carga máxima: 150 kg
Peso: ≈700 g
Uso ideal: Automasaje y movilidad
Color: Gris',2);
INSERT INTO producto VALUES ('EN13','C003','Tabla de equilibrio Estabilidad Pro','Tabla redonda de madera con superficie antideslizante para trabajar equilibrio, tobillos y rodillas. Útil para prevenir lesiones y para rehabilitación.','U',46.7,'S','N','S',NULL,'Madera resistente
Superficie antideslizante
Inclinación en todas las direcciones','Diámetro: 40 cm
Material: Madera con superficie de goma
Inclinación: Hasta 15°
Carga máxima: 150 kg
Uso ideal: Equilibrio y tobillos
Color: Madera y negro',2);
INSERT INTO producto VALUES ('EN14','C003','Kit de resistencia para tobillos','Set de cuatro tubos elásticos con dos tobilleras acolchadas y mosquetones para trabajar piernas y glúteos. Incluye bolsa de malla.','U',28.9,'S','N','S',NULL,'4 tubos de distinta resistencia
2 tobilleras acolchadas
Bolsa de malla y mosquetones','Contenido: 4 tubos, 2 tobilleras y mosquetones
Resistencia: Ligera, media, fuerte y extra fuerte
Ajuste: Velcro
Material: Neopreno y látex
Uso ideal: Piernas y glúteos
Color: Verde, azul, rojo y negro',2);
INSERT INTO producto VALUES ('EN15','C003','Trineo de arrastre Fuerza Máxima','Trineo de acero para empujar o arrastrar con discos de peso. Incluye arnés y cuerda para trabajar fuerza y aceleración en césped o pista.','U',209,'S','N','S',NULL,'Acero resistente
Postes para empujar y para discos
Arnés y cuerda incluidos','Material: Acero
Peso propio: ≈15 kg
Carga: Discos de hasta 100 kg
Superficie: Césped y pista
Uso ideal: Fuerza y aceleración
Color: Negro',2);
INSERT INTO producto VALUES ('EN16','C003','Set de vallas de entrenamiento ajustables','Set de cinco vallas livianas de altura ajustable para trabajar técnica de carrera, saltos y coordinación.','U',54.2,'S','N','S','Nuevo','5 vallas livianas
Altura ajustable
Base estable que no se voltea','Contenido: 5 vallas
Alturas: 15, 23 y 30 cm
Material: PVC resistente
Peso: ≈400 g cada una
Uso ideal: Técnica y saltos
Color: Amarillo neón',2);
INSERT INTO producto VALUES ('EN17','C003','Mancuerna ajustable con base','Mancuerna que cambia de peso con un selector giratorio: reemplaza a varias mancuernas en poco espacio. Se guarda en su base.','U',139.6,'S','N','S','Nuevo','Selector de peso giratorio
Reemplaza a varias mancuernas
Base para guardarla','Peso: De 2.5 a 24 kg
Ajuste: Selector giratorio
Incluye: Base de apoyo
Material: Acero y plástico reforzado
Uso ideal: Fuerza en casa
Color: Negro y gris',2);
INSERT INTO producto VALUES ('EN18','C003','Caminadora curva sin motor','Caminadora de banda curva que se mueve con tu propio paso, sin electricidad. Ideal para sprints e intervalos: tú marcas la velocidad.','U',1890,'S','N','S','Nuevo','Banda curva sin motor
Pantalla de velocidad y distancia
Ideal para sprints e intervalos','Banda: Curva de lamas
Motor: No necesita
Pantalla: Velocidad, tiempo y distancia
Carga máxima: 150 kg
Uso ideal: Sprints e intervalos
Color: Negro',2);
INSERT INTO producto VALUES ('EN19','C003','Cinturón de lastre con cadena','Cinturón acolchado con cadena para colgar discos de peso. Ideal para fondos y dominadas con carga extra.','U',42.3,'S','N','S','Nuevo','Cinturón acolchado
Cadena de acero con mosquetón
Para fondos y dominadas','Cinturón: Acolchado y ajustable
Cadena: Acero, 90 cm
Carga máxima: 45 kg
Material: Nylon y acero
Uso ideal: Fondos y dominadas
Color: Negro y crema',2);
INSERT INTO producto VALUES ('EN20','C003','Rueda abdominal Estabilidad Core','Rueda con mangos antideslizantes para trabajar abdomen, espalda y hombros. Su llanta ancha da estabilidad en cada rodada.','U',18.9,'S','N','S','Nuevo','Llanta ancha y estable
Mangos antideslizantes
Liviana y fácil de guardar','Diámetro: ≈18 cm
Mangos: Espuma antideslizante
Carga máxima: 120 kg
Peso: ≈700 g
Uso ideal: Abdomen y core
Color: Negro y lima',2);
INSERT INTO producto VALUES ('EN21','C003','Bandas de restricción de flujo BFR','Bandas elásticas con perilla de inflado y manómetro para entrenar con restricción de flujo sanguíneo (BFR), usadas en fuerza y recuperación con cargas bajas.','U',64.5,'S','N','S','Nuevo','Perilla de inflado
Manómetro de presión
Ajuste elástico','Contenido: Bandas con 2 perillas y manómetro
Presión: Regulable
Ajuste: Elástico con hebilla
Material: Nylon y caucho
Uso ideal: Fuerza y recuperación con poca carga
Color: Negro y azul',2);
INSERT INTO producto VALUES ('FL','C003','Kit de tubos de resistencia con manijas','Set de cinco tubos elásticos de distinta resistencia con manijas, tobilleras y anclaje de puerta. Permite entrenar todo el cuerpo en casa o en el parque.','U',36.8,'S','N','S',NULL,'5 tubos de distinta resistencia
Manijas, tobilleras y anclaje de puerta
Bolsa para guardarlo','Contenido: 5 tubos, 2 manijas, 2 tobilleras y anclaje
Resistencia: De 5 a 30 kg cada tubo
Largo: ≈120 cm por tubo
Incluye: Bolsa de transporte
Uso ideal: Fuerza y tonificación
Color: Amarillo, verde, rojo, azul y negro',2);
INSERT INTO producto VALUES ('PV','C003','Chaleco de peso ajustable Fuerza Élite','Chaleco con bolsillos para placas de peso que agrega carga a tus carreras, saltos y ejercicios de fuerza. Se ajusta con correas y hebillas y no rebota.','U',96.4,'S','N','S','Nuevo','Peso ajustable con placas
Correas y hebillas de ajuste
Acolchado en los hombros','Peso: Ajustable hasta 20 kg
Talla: Única, ajustable
Cierre: Hebillas y velcro
Material: Nylon reforzado
Uso ideal: Fuerza, carrera y saltos
Color: Negro',2);
INSERT INTO producto VALUES ('SC','C003','Paracaídas de Velocidad Pro','Paracaídas de resistencia que se abre al correr y obliga a empujar con más fuerza. Mejora la aceleración y la potencia en carreras cortas. Incluye arnés ajustable.','U',29.75,'S','N','S',NULL,'Resistencia que aumenta con la velocidad
Arnés ajustable de liberación rápida
Plegable y liviano','Diámetro: ≈140 cm
Arnés: Ajustable con liberación rápida
Resistencia: Aumenta con tu velocidad
Material: Nylon resistente
Uso ideal: Carreras cortas y arranques
Color: Azul y negro',2);

--PRODUCTO_TALLA
INSERT INTO producto_talla VALUES ('E01','34');
INSERT INTO producto_talla VALUES ('E01','40');
INSERT INTO producto_talla VALUES ('LR','36');
INSERT INTO producto_talla VALUES ('LR','36.5');
INSERT INTO producto_talla VALUES ('LR','37');
INSERT INTO producto_talla VALUES ('LR','37.5');
INSERT INTO producto_talla VALUES ('LR','38');
INSERT INTO producto_talla VALUES ('LR','38.5');
INSERT INTO producto_talla VALUES ('LR','39');
INSERT INTO producto_talla VALUES ('LR','40');
INSERT INTO producto_talla VALUES ('OC','36');
INSERT INTO producto_talla VALUES ('OC','36.5');
INSERT INTO producto_talla VALUES ('OC','37');
INSERT INTO producto_talla VALUES ('OC','37.5');
INSERT INTO producto_talla VALUES ('OC','38');
INSERT INTO producto_talla VALUES ('OC','38.5');
INSERT INTO producto_talla VALUES ('OC','39');
INSERT INTO producto_talla VALUES ('OC','40');
INSERT INTO producto_talla VALUES ('SF','39');
INSERT INTO producto_talla VALUES ('SF','40');
INSERT INTO producto_talla VALUES ('SF','41');
INSERT INTO producto_talla VALUES ('SF','42');
INSERT INTO producto_talla VALUES ('SF','43');
INSERT INTO producto_talla VALUES ('SF','44');
INSERT INTO producto_talla VALUES ('SF','45');
INSERT INTO producto_talla VALUES ('TN','37');
INSERT INTO producto_talla VALUES ('TN','38');
INSERT INTO producto_talla VALUES ('TN','39');
INSERT INTO producto_talla VALUES ('TN','40');
INSERT INTO producto_talla VALUES ('TN','41');
INSERT INTO producto_talla VALUES ('TN','42');
INSERT INTO producto_talla VALUES ('TN','43');
INSERT INTO producto_talla VALUES ('TN','44');
INSERT INTO producto_talla VALUES ('TN','45');
INSERT INTO producto_talla VALUES ('VX','39');
INSERT INTO producto_talla VALUES ('VX','40');
INSERT INTO producto_talla VALUES ('VX','41');
INSERT INTO producto_talla VALUES ('VX','42');
INSERT INTO producto_talla VALUES ('VX','43');
INSERT INTO producto_talla VALUES ('VX','44');
INSERT INTO producto_talla VALUES ('VX','45');
INSERT INTO producto_talla VALUES ('ZH01','39');
INSERT INTO producto_talla VALUES ('ZH01','40');
INSERT INTO producto_talla VALUES ('ZH01','41');
INSERT INTO producto_talla VALUES ('ZH01','42');
INSERT INTO producto_talla VALUES ('ZH01','43');
INSERT INTO producto_talla VALUES ('ZH01','44');
INSERT INTO producto_talla VALUES ('ZH01','45');
INSERT INTO producto_talla VALUES ('ZH02','39');
INSERT INTO producto_talla VALUES ('ZH02','40');
INSERT INTO producto_talla VALUES ('ZH02','41');
INSERT INTO producto_talla VALUES ('ZH02','42');
INSERT INTO producto_talla VALUES ('ZH02','43');
INSERT INTO producto_talla VALUES ('ZH02','44');
INSERT INTO producto_talla VALUES ('ZH02','45');
INSERT INTO producto_talla VALUES ('ZH03','39');
INSERT INTO producto_talla VALUES ('ZH03','40');
INSERT INTO producto_talla VALUES ('ZH03','41');
INSERT INTO producto_talla VALUES ('ZH03','42');
INSERT INTO producto_talla VALUES ('ZH03','43');
INSERT INTO producto_talla VALUES ('ZH03','44');
INSERT INTO producto_talla VALUES ('ZH03','45');
INSERT INTO producto_talla VALUES ('ZH04','39');
INSERT INTO producto_talla VALUES ('ZH04','40');
INSERT INTO producto_talla VALUES ('ZH04','41');
INSERT INTO producto_talla VALUES ('ZH04','42');
INSERT INTO producto_talla VALUES ('ZH04','43');
INSERT INTO producto_talla VALUES ('ZH04','44');
INSERT INTO producto_talla VALUES ('ZH04','45');
INSERT INTO producto_talla VALUES ('ZH05','39');
INSERT INTO producto_talla VALUES ('ZH05','40');
INSERT INTO producto_talla VALUES ('ZH05','41');
INSERT INTO producto_talla VALUES ('ZH05','42');
INSERT INTO producto_talla VALUES ('ZH05','43');
INSERT INTO producto_talla VALUES ('ZH05','44');
INSERT INTO producto_talla VALUES ('ZH05','45');
INSERT INTO producto_talla VALUES ('ZH06','39');
INSERT INTO producto_talla VALUES ('ZH06','40');
INSERT INTO producto_talla VALUES ('ZH06','41');
INSERT INTO producto_talla VALUES ('ZH06','42');
INSERT INTO producto_talla VALUES ('ZH06','43');
INSERT INTO producto_talla VALUES ('ZH06','44');
INSERT INTO producto_talla VALUES ('ZH06','45');
INSERT INTO producto_talla VALUES ('ZH07','39');
INSERT INTO producto_talla VALUES ('ZH07','40');
INSERT INTO producto_talla VALUES ('ZH07','41');
INSERT INTO producto_talla VALUES ('ZH07','42');
INSERT INTO producto_talla VALUES ('ZH07','43');
INSERT INTO producto_talla VALUES ('ZH07','44');
INSERT INTO producto_talla VALUES ('ZH07','45');
INSERT INTO producto_talla VALUES ('ZH08','39');
INSERT INTO producto_talla VALUES ('ZH08','40');
INSERT INTO producto_talla VALUES ('ZH08','41');
INSERT INTO producto_talla VALUES ('ZH08','42');
INSERT INTO producto_talla VALUES ('ZH08','43');
INSERT INTO producto_talla VALUES ('ZH08','44');
INSERT INTO producto_talla VALUES ('ZH08','45');
INSERT INTO producto_talla VALUES ('ZH09','39');
INSERT INTO producto_talla VALUES ('ZH09','40');
INSERT INTO producto_talla VALUES ('ZH09','41');
INSERT INTO producto_talla VALUES ('ZH09','42');
INSERT INTO producto_talla VALUES ('ZH09','43');
INSERT INTO producto_talla VALUES ('ZH09','44');
INSERT INTO producto_talla VALUES ('ZH09','45');
INSERT INTO producto_talla VALUES ('ZH10','39');
INSERT INTO producto_talla VALUES ('ZH10','40');
INSERT INTO producto_talla VALUES ('ZH10','41');
INSERT INTO producto_talla VALUES ('ZH10','42');
INSERT INTO producto_talla VALUES ('ZH10','43');
INSERT INTO producto_talla VALUES ('ZH10','44');
INSERT INTO producto_talla VALUES ('ZH10','45');
INSERT INTO producto_talla VALUES ('ZH11','39');
INSERT INTO producto_talla VALUES ('ZH11','40');
INSERT INTO producto_talla VALUES ('ZH11','41');
INSERT INTO producto_talla VALUES ('ZH11','42');
INSERT INTO producto_talla VALUES ('ZH11','43');
INSERT INTO producto_talla VALUES ('ZH11','44');
INSERT INTO producto_talla VALUES ('ZH11','45');
INSERT INTO producto_talla VALUES ('ZH12','39');
INSERT INTO producto_talla VALUES ('ZH12','40');
INSERT INTO producto_talla VALUES ('ZH12','41');
INSERT INTO producto_talla VALUES ('ZH12','42');
INSERT INTO producto_talla VALUES ('ZH12','43');
INSERT INTO producto_talla VALUES ('ZH12','44');
INSERT INTO producto_talla VALUES ('ZH12','45');
INSERT INTO producto_talla VALUES ('ZH13','39');
INSERT INTO producto_talla VALUES ('ZH13','40');
INSERT INTO producto_talla VALUES ('ZH13','41');
INSERT INTO producto_talla VALUES ('ZH13','42');
INSERT INTO producto_talla VALUES ('ZH13','43');
INSERT INTO producto_talla VALUES ('ZH13','44');
INSERT INTO producto_talla VALUES ('ZH13','45');
INSERT INTO producto_talla VALUES ('ZH14','39');
INSERT INTO producto_talla VALUES ('ZH14','40');
INSERT INTO producto_talla VALUES ('ZH14','41');
INSERT INTO producto_talla VALUES ('ZH14','42');
INSERT INTO producto_talla VALUES ('ZH14','43');
INSERT INTO producto_talla VALUES ('ZH14','44');
INSERT INTO producto_talla VALUES ('ZH14','45');
INSERT INTO producto_talla VALUES ('ZH15','39');
INSERT INTO producto_talla VALUES ('ZH15','40');
INSERT INTO producto_talla VALUES ('ZH15','41');
INSERT INTO producto_talla VALUES ('ZH15','42');
INSERT INTO producto_talla VALUES ('ZH15','43');
INSERT INTO producto_talla VALUES ('ZH15','44');
INSERT INTO producto_talla VALUES ('ZH15','45');
INSERT INTO producto_talla VALUES ('ZH16','39');
INSERT INTO producto_talla VALUES ('ZH16','40');
INSERT INTO producto_talla VALUES ('ZH16','41');
INSERT INTO producto_talla VALUES ('ZH16','42');
INSERT INTO producto_talla VALUES ('ZH16','43');
INSERT INTO producto_talla VALUES ('ZH16','44');
INSERT INTO producto_talla VALUES ('ZH16','45');
INSERT INTO producto_talla VALUES ('ZH17','39');
INSERT INTO producto_talla VALUES ('ZH17','40');
INSERT INTO producto_talla VALUES ('ZH17','41');
INSERT INTO producto_talla VALUES ('ZH17','42');
INSERT INTO producto_talla VALUES ('ZH17','43');
INSERT INTO producto_talla VALUES ('ZH17','44');
INSERT INTO producto_talla VALUES ('ZH17','45');
INSERT INTO producto_talla VALUES ('ZH18','39');
INSERT INTO producto_talla VALUES ('ZH18','40');
INSERT INTO producto_talla VALUES ('ZH18','41');
INSERT INTO producto_talla VALUES ('ZH18','42');
INSERT INTO producto_talla VALUES ('ZH18','43');
INSERT INTO producto_talla VALUES ('ZH18','44');
INSERT INTO producto_talla VALUES ('ZH18','45');
INSERT INTO producto_talla VALUES ('ZM01','36');
INSERT INTO producto_talla VALUES ('ZM01','36.5');
INSERT INTO producto_talla VALUES ('ZM01','37');
INSERT INTO producto_talla VALUES ('ZM01','37.5');
INSERT INTO producto_talla VALUES ('ZM01','38');
INSERT INTO producto_talla VALUES ('ZM01','38.5');
INSERT INTO producto_talla VALUES ('ZM01','39');
INSERT INTO producto_talla VALUES ('ZM01','40');
INSERT INTO producto_talla VALUES ('ZM02','36');
INSERT INTO producto_talla VALUES ('ZM02','36.5');
INSERT INTO producto_talla VALUES ('ZM02','37');
INSERT INTO producto_talla VALUES ('ZM02','37.5');
INSERT INTO producto_talla VALUES ('ZM02','38');
INSERT INTO producto_talla VALUES ('ZM02','38.5');
INSERT INTO producto_talla VALUES ('ZM02','39');
INSERT INTO producto_talla VALUES ('ZM02','40');
INSERT INTO producto_talla VALUES ('ZM03','36');
INSERT INTO producto_talla VALUES ('ZM03','36.5');
INSERT INTO producto_talla VALUES ('ZM03','37');
INSERT INTO producto_talla VALUES ('ZM03','37.5');
INSERT INTO producto_talla VALUES ('ZM03','38');
INSERT INTO producto_talla VALUES ('ZM03','38.5');
INSERT INTO producto_talla VALUES ('ZM03','39');
INSERT INTO producto_talla VALUES ('ZM03','40');
INSERT INTO producto_talla VALUES ('ZM04','36');
INSERT INTO producto_talla VALUES ('ZM04','36.5');
INSERT INTO producto_talla VALUES ('ZM04','37');
INSERT INTO producto_talla VALUES ('ZM04','37.5');
INSERT INTO producto_talla VALUES ('ZM04','38');
INSERT INTO producto_talla VALUES ('ZM04','38.5');
INSERT INTO producto_talla VALUES ('ZM04','39');
INSERT INTO producto_talla VALUES ('ZM04','40');
INSERT INTO producto_talla VALUES ('ZM05','36');
INSERT INTO producto_talla VALUES ('ZM05','36.5');
INSERT INTO producto_talla VALUES ('ZM05','37');
INSERT INTO producto_talla VALUES ('ZM05','37.5');
INSERT INTO producto_talla VALUES ('ZM05','38');
INSERT INTO producto_talla VALUES ('ZM05','38.5');
INSERT INTO producto_talla VALUES ('ZM05','39');
INSERT INTO producto_talla VALUES ('ZM05','40');
INSERT INTO producto_talla VALUES ('ZM06','36');
INSERT INTO producto_talla VALUES ('ZM06','36.5');
INSERT INTO producto_talla VALUES ('ZM06','37');
INSERT INTO producto_talla VALUES ('ZM06','37.5');
INSERT INTO producto_talla VALUES ('ZM06','38');
INSERT INTO producto_talla VALUES ('ZM06','38.5');
INSERT INTO producto_talla VALUES ('ZM06','39');
INSERT INTO producto_talla VALUES ('ZM06','40');
INSERT INTO producto_talla VALUES ('ZM07','36');
INSERT INTO producto_talla VALUES ('ZM07','36.5');
INSERT INTO producto_talla VALUES ('ZM07','37');
INSERT INTO producto_talla VALUES ('ZM07','37.5');
INSERT INTO producto_talla VALUES ('ZM07','38');
INSERT INTO producto_talla VALUES ('ZM07','38.5');
INSERT INTO producto_talla VALUES ('ZM07','39');
INSERT INTO producto_talla VALUES ('ZM07','40');
INSERT INTO producto_talla VALUES ('ZM08','36');
INSERT INTO producto_talla VALUES ('ZM08','36.5');
INSERT INTO producto_talla VALUES ('ZM08','37');
INSERT INTO producto_talla VALUES ('ZM08','37.5');
INSERT INTO producto_talla VALUES ('ZM08','38');
INSERT INTO producto_talla VALUES ('ZM08','38.5');
INSERT INTO producto_talla VALUES ('ZM08','39');
INSERT INTO producto_talla VALUES ('ZM08','40');
INSERT INTO producto_talla VALUES ('ZM09','36');
INSERT INTO producto_talla VALUES ('ZM09','36.5');
INSERT INTO producto_talla VALUES ('ZM09','37');
INSERT INTO producto_talla VALUES ('ZM09','37.5');
INSERT INTO producto_talla VALUES ('ZM09','38');
INSERT INTO producto_talla VALUES ('ZM09','38.5');
INSERT INTO producto_talla VALUES ('ZM09','39');
INSERT INTO producto_talla VALUES ('ZM09','40');
INSERT INTO producto_talla VALUES ('ZM10','36');
INSERT INTO producto_talla VALUES ('ZM10','36.5');
INSERT INTO producto_talla VALUES ('ZM10','37');
INSERT INTO producto_talla VALUES ('ZM10','37.5');
INSERT INTO producto_talla VALUES ('ZM10','38');
INSERT INTO producto_talla VALUES ('ZM10','38.5');
INSERT INTO producto_talla VALUES ('ZM10','39');
INSERT INTO producto_talla VALUES ('ZM10','40');
INSERT INTO producto_talla VALUES ('ZM11','36');
INSERT INTO producto_talla VALUES ('ZM11','36.5');
INSERT INTO producto_talla VALUES ('ZM11','37');
INSERT INTO producto_talla VALUES ('ZM11','37.5');
INSERT INTO producto_talla VALUES ('ZM11','38');
INSERT INTO producto_talla VALUES ('ZM11','38.5');
INSERT INTO producto_talla VALUES ('ZM11','39');
INSERT INTO producto_talla VALUES ('ZM11','40');
INSERT INTO producto_talla VALUES ('ZM12','36');
INSERT INTO producto_talla VALUES ('ZM12','36.5');
INSERT INTO producto_talla VALUES ('ZM12','37');
INSERT INTO producto_talla VALUES ('ZM12','37.5');
INSERT INTO producto_talla VALUES ('ZM12','38');
INSERT INTO producto_talla VALUES ('ZM12','38.5');
INSERT INTO producto_talla VALUES ('ZM12','39');
INSERT INTO producto_talla VALUES ('ZM12','40');
INSERT INTO producto_talla VALUES ('ZM13','36');
INSERT INTO producto_talla VALUES ('ZM13','36.5');
INSERT INTO producto_talla VALUES ('ZM13','37');
INSERT INTO producto_talla VALUES ('ZM13','37.5');
INSERT INTO producto_talla VALUES ('ZM13','38');
INSERT INTO producto_talla VALUES ('ZM13','38.5');
INSERT INTO producto_talla VALUES ('ZM13','39');
INSERT INTO producto_talla VALUES ('ZM13','40');
INSERT INTO producto_talla VALUES ('ZM14','36');
INSERT INTO producto_talla VALUES ('ZM14','36.5');
INSERT INTO producto_talla VALUES ('ZM14','37');
INSERT INTO producto_talla VALUES ('ZM14','37.5');
INSERT INTO producto_talla VALUES ('ZM14','38');
INSERT INTO producto_talla VALUES ('ZM14','38.5');
INSERT INTO producto_talla VALUES ('ZM14','39');
INSERT INTO producto_talla VALUES ('ZM14','40');
INSERT INTO producto_talla VALUES ('ZM15','36');
INSERT INTO producto_talla VALUES ('ZM15','36.5');
INSERT INTO producto_talla VALUES ('ZM15','37');
INSERT INTO producto_talla VALUES ('ZM15','37.5');
INSERT INTO producto_talla VALUES ('ZM15','38');
INSERT INTO producto_talla VALUES ('ZM15','38.5');
INSERT INTO producto_talla VALUES ('ZM15','39');
INSERT INTO producto_talla VALUES ('ZM15','40');
INSERT INTO producto_talla VALUES ('ZM16','36');
INSERT INTO producto_talla VALUES ('ZM16','36.5');
INSERT INTO producto_talla VALUES ('ZM16','37');
INSERT INTO producto_talla VALUES ('ZM16','37.5');
INSERT INTO producto_talla VALUES ('ZM16','38');
INSERT INTO producto_talla VALUES ('ZM16','38.5');
INSERT INTO producto_talla VALUES ('ZM16','39');
INSERT INTO producto_talla VALUES ('ZM16','40');
INSERT INTO producto_talla VALUES ('ZM17','36');
INSERT INTO producto_talla VALUES ('ZM17','36.5');
INSERT INTO producto_talla VALUES ('ZM17','37');
INSERT INTO producto_talla VALUES ('ZM17','37.5');
INSERT INTO producto_talla VALUES ('ZM17','38');
INSERT INTO producto_talla VALUES ('ZM17','38.5');
INSERT INTO producto_talla VALUES ('ZM17','39');
INSERT INTO producto_talla VALUES ('ZM17','40');
INSERT INTO producto_talla VALUES ('ZM18','36');
INSERT INTO producto_talla VALUES ('ZM18','36.5');
INSERT INTO producto_talla VALUES ('ZM18','37');
INSERT INTO producto_talla VALUES ('ZM18','37.5');
INSERT INTO producto_talla VALUES ('ZM18','38');
INSERT INTO producto_talla VALUES ('ZM18','38.5');
INSERT INTO producto_talla VALUES ('ZM18','39');
INSERT INTO producto_talla VALUES ('ZM18','40');
INSERT INTO producto_talla VALUES ('AU','U');
INSERT INTO producto_talla VALUES ('CB','U');
INSERT INTO producto_talla VALUES ('HB','U');
INSERT INTO producto_talla VALUES ('PT','U');
INSERT INTO producto_talla VALUES ('SA','U');
INSERT INTO producto_talla VALUES ('SP','U');
INSERT INTO producto_talla VALUES ('TH02','U');
INSERT INTO producto_talla VALUES ('TH03','U');
INSERT INTO producto_talla VALUES ('TH05','U');
INSERT INTO producto_talla VALUES ('TH07','U');
INSERT INTO producto_talla VALUES ('TH08','U');
INSERT INTO producto_talla VALUES ('TH09','U');
INSERT INTO producto_talla VALUES ('TH10','U');
INSERT INTO producto_talla VALUES ('TH11','U');
INSERT INTO producto_talla VALUES ('TH12','U');
INSERT INTO producto_talla VALUES ('TH14','U');
INSERT INTO producto_talla VALUES ('TH15','U');
INSERT INTO producto_talla VALUES ('TM01','U');
INSERT INTO producto_talla VALUES ('TM02','U');
INSERT INTO producto_talla VALUES ('TM03','U');
INSERT INTO producto_talla VALUES ('TM07','U');
INSERT INTO producto_talla VALUES ('TM08','U');
INSERT INTO producto_talla VALUES ('TM09','U');
INSERT INTO producto_talla VALUES ('TM10','U');
INSERT INTO producto_talla VALUES ('TM11','U');
INSERT INTO producto_talla VALUES ('TM12','U');
INSERT INTO producto_talla VALUES ('TM13','U');
INSERT INTO producto_talla VALUES ('TM14','U');
INSERT INTO producto_talla VALUES ('TM15','U');
INSERT INTO producto_talla VALUES ('AT','U');
INSERT INTO producto_talla VALUES ('CM','U');
INSERT INTO producto_talla VALUES ('EN07','U');
INSERT INTO producto_talla VALUES ('EN08','U');
INSERT INTO producto_talla VALUES ('EN09','U');
INSERT INTO producto_talla VALUES ('EN10','U');
INSERT INTO producto_talla VALUES ('EN11','U');
INSERT INTO producto_talla VALUES ('EN12','U');
INSERT INTO producto_talla VALUES ('EN13','U');
INSERT INTO producto_talla VALUES ('EN14','U');
INSERT INTO producto_talla VALUES ('EN15','U');
INSERT INTO producto_talla VALUES ('EN16','U');
INSERT INTO producto_talla VALUES ('EN17','U');
INSERT INTO producto_talla VALUES ('EN18','U');
INSERT INTO producto_talla VALUES ('EN19','U');
INSERT INTO producto_talla VALUES ('EN20','U');
INSERT INTO producto_talla VALUES ('EN21','U');
INSERT INTO producto_talla VALUES ('FL','U');
INSERT INTO producto_talla VALUES ('PV','U');
INSERT INTO producto_talla VALUES ('SC','U');

--PRODUCTO_IMAGEN
INSERT INTO producto_imagen VALUES ('E01',1,'img/productos/e01-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('E01',2,'img/productos/e01-2.jpg','vista 2');
INSERT INTO producto_imagen VALUES ('E01',3,'img/productos/e01-3.jpg','vista 3');
INSERT INTO producto_imagen VALUES ('E01',4,'https://baisrbbblgwaghqnhsow.supabase.co/storage/v1/object/public/productos/e01/1796387897277.jpg','otra vista');
INSERT INTO producto_imagen VALUES ('LR',1,'img/productos/lr-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('LR',2,'img/productos/lr-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('LR',3,'img/productos/lr-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('OC',1,'img/productos/oc-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('OC',2,'img/productos/oc-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('OC',3,'img/productos/oc-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('SF',1,'img/productos/sf-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('SF',2,'img/productos/sf-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('SF',3,'img/productos/sf-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('TN',1,'img/productos/tn-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('TN',2,'img/productos/tn-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('TN',3,'img/productos/tn-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('VX',1,'img/productos/vx-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('VX',2,'img/productos/vx-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('VX',3,'img/productos/vx-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH01',1,'img/productos/zh01-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH01',2,'img/productos/zh01-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH01',3,'img/productos/zh01-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH02',1,'img/productos/zh02-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH02',2,'img/productos/zh02-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH02',3,'img/productos/zh02-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH03',1,'img/productos/zh03-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH03',2,'img/productos/zh03-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH03',3,'img/productos/zh03-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH04',1,'img/productos/zh04-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH04',2,'img/productos/zh04-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH04',3,'img/productos/zh04-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH05',1,'img/productos/zh05-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH05',2,'img/productos/zh05-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH05',3,'img/productos/zh05-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH06',1,'img/productos/zh06-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH06',2,'img/productos/zh06-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH06',3,'img/productos/zh06-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH07',1,'img/productos/zh07-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH07',2,'img/productos/zh07-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH07',3,'img/productos/zh07-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH08',1,'img/productos/zh08-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH08',2,'img/productos/zh08-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH08',3,'img/productos/zh08-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH09',1,'img/productos/zh09-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH09',2,'img/productos/zh09-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH09',3,'img/productos/zh09-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH10',1,'img/productos/zh10-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH10',2,'img/productos/zh10-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH10',3,'img/productos/zh10-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH11',1,'img/productos/zh11-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH11',2,'img/productos/zh11-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH11',3,'img/productos/zh11-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH12',1,'img/productos/zh12-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH12',2,'img/productos/zh12-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH12',3,'img/productos/zh12-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH13',1,'img/productos/zh13-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH13',2,'img/productos/zh13-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH13',3,'img/productos/zh13-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH14',1,'img/productos/zh14-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH14',2,'img/productos/zh14-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH14',3,'img/productos/zh14-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH15',1,'img/productos/zh15-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH15',2,'img/productos/zh15-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH15',3,'img/productos/zh15-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH16',1,'img/productos/zh16-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH16',2,'img/productos/zh16-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH16',3,'img/productos/zh16-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH17',1,'img/productos/zh17-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH17',2,'img/productos/zh17-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH17',3,'img/productos/zh17-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZH18',1,'img/productos/zh18-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZH18',2,'img/productos/zh18-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZH18',3,'img/productos/zh18-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM01',1,'img/productos/zm01-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM01',2,'img/productos/zm01-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM01',3,'img/productos/zm01-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM02',1,'img/productos/zm02-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM02',2,'img/productos/zm02-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM02',3,'img/productos/zm02-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM03',1,'img/productos/zm03-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM03',2,'img/productos/zm03-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM03',3,'img/productos/zm03-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM04',1,'img/productos/zm04-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM04',2,'img/productos/zm04-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM04',3,'img/productos/zm04-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM05',1,'img/productos/zm05-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM05',2,'img/productos/zm05-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM05',3,'img/productos/zm05-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM06',1,'img/productos/zm06-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM06',2,'img/productos/zm06-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM06',3,'img/productos/zm06-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM07',1,'img/productos/zm07-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM07',2,'img/productos/zm07-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM07',3,'img/productos/zm07-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM08',1,'img/productos/zm08-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM08',2,'img/productos/zm08-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM08',3,'img/productos/zm08-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM09',1,'img/productos/zm09-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM09',2,'img/productos/zm09-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM09',3,'img/productos/zm09-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM10',1,'img/productos/zm10-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM10',2,'img/productos/zm10-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM10',3,'img/productos/zm10-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM11',1,'img/productos/zm11-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM11',2,'img/productos/zm11-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM11',3,'img/productos/zm11-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM12',1,'img/productos/zm12-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM12',2,'img/productos/zm12-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM12',3,'img/productos/zm12-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM13',1,'img/productos/zm13-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM13',2,'img/productos/zm13-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM13',3,'img/productos/zm13-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM14',1,'img/productos/zm14-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM14',2,'img/productos/zm14-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM14',3,'img/productos/zm14-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM15',1,'img/productos/zm15-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM15',2,'img/productos/zm15-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM15',3,'img/productos/zm15-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM16',1,'img/productos/zm16-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM16',2,'img/productos/zm16-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM16',3,'img/productos/zm16-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM17',1,'img/productos/zm17-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM17',2,'img/productos/zm17-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM17',3,'img/productos/zm17-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('ZM18',1,'img/productos/zm18-1.jpg','par completo');
INSERT INTO producto_imagen VALUES ('ZM18',2,'img/productos/zm18-2.jpg','zapatilla izquierda');
INSERT INTO producto_imagen VALUES ('ZM18',3,'img/productos/zm18-3.jpg','zapatilla derecha');
INSERT INTO producto_imagen VALUES ('AU',1,'img/productos/au-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('AU',2,'img/productos/au-2.jpg','pantalla');
INSERT INTO producto_imagen VALUES ('AU',3,'img/productos/au-3.jpg','correa');
INSERT INTO producto_imagen VALUES ('CB',1,'img/productos/cb-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('CB',2,'img/productos/cb-2.jpg','sensor');
INSERT INTO producto_imagen VALUES ('CB',3,'img/productos/cb-3.jpg','correa');
INSERT INTO producto_imagen VALUES ('HB',1,'img/productos/hb-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('HB',2,'img/productos/hb-2.jpg','botella');
INSERT INTO producto_imagen VALUES ('HB',3,'img/productos/hb-3.jpg','bolsillo');
INSERT INTO producto_imagen VALUES ('PT',1,'img/productos/pt-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('PT',2,'img/productos/pt-2.jpg','pantalla');
INSERT INTO producto_imagen VALUES ('PT',3,'img/productos/pt-3.jpg','correa y botones');
INSERT INTO producto_imagen VALUES ('SA',1,'img/productos/sa-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('SA',2,'img/productos/sa-2.jpg','auricular');
INSERT INTO producto_imagen VALUES ('SA',3,'img/productos/sa-3.jpg','arco y botones');
INSERT INTO producto_imagen VALUES ('SP',1,'img/productos/sp-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('SP',2,'img/productos/sp-2.jpg','sensor');
INSERT INTO producto_imagen VALUES ('SP',3,'img/productos/sp-3.jpg','sensor en la zapatilla');
INSERT INTO producto_imagen VALUES ('TH02',1,'img/productos/th02-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH02',2,'img/productos/th02-2.jpg','estuche de carga');
INSERT INTO producto_imagen VALUES ('TH02',3,'img/productos/th02-3.jpg','auricular');
INSERT INTO producto_imagen VALUES ('TH03',1,'img/productos/th03-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH03',2,'img/productos/th03-2.jpg','botella');
INSERT INTO producto_imagen VALUES ('TH03',3,'img/productos/th03-3.jpg','bolsillo');
INSERT INTO producto_imagen VALUES ('TH05',1,'img/productos/th05-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH05',2,'img/productos/th05-2.jpg','pantalla en el lente');
INSERT INTO producto_imagen VALUES ('TH05',3,'img/productos/th05-3.jpg','montura');
INSERT INTO producto_imagen VALUES ('TH07',1,'img/productos/th07-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH07',2,'img/productos/th07-2.jpg','sensores');
INSERT INTO producto_imagen VALUES ('TH07',3,'img/productos/th07-3.jpg','exterior');
INSERT INTO producto_imagen VALUES ('TH08',1,'img/productos/th08-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH08',2,'img/productos/th08-2.jpg','plantilla con sensor');
INSERT INTO producto_imagen VALUES ('TH08',3,'img/productos/th08-3.jpg','base de la plantilla');
INSERT INTO producto_imagen VALUES ('TH09',1,'img/productos/th09-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH09',2,'img/productos/th09-2.jpg','pantalla frontal');
INSERT INTO producto_imagen VALUES ('TH09',3,'img/productos/th09-3.jpg','lente y soporte');
INSERT INTO producto_imagen VALUES ('TH10',1,'img/productos/th10-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH10',2,'img/productos/th10-2.jpg','pantalla');
INSERT INTO producto_imagen VALUES ('TH10',3,'img/productos/th10-3.jpg','mosquetón');
INSERT INTO producto_imagen VALUES ('TH11',1,'img/productos/th11-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH11',2,'img/productos/th11-2.jpg','tapa con luz');
INSERT INTO producto_imagen VALUES ('TH11',3,'img/productos/th11-3.jpg','cuerpo');
INSERT INTO producto_imagen VALUES ('TH12',1,'img/productos/th12-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH12',2,'img/productos/th12-2.jpg','cabezal y panel de control');
INSERT INTO producto_imagen VALUES ('TH12',3,'img/productos/th12-3.jpg','cabezales');
INSERT INTO producto_imagen VALUES ('TH14',1,'img/productos/th14-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH14',2,'img/productos/th14-2.jpg','luces LED');
INSERT INTO producto_imagen VALUES ('TH14',3,'img/productos/th14-3.jpg','cinta');
INSERT INTO producto_imagen VALUES ('TH15',1,'img/productos/th15-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TH15',2,'img/productos/th15-2.jpg','sensor');
INSERT INTO producto_imagen VALUES ('TH15',3,'img/productos/th15-3.jpg','bisagra y ajuste');
INSERT INTO producto_imagen VALUES ('TM01',1,'img/productos/tm01-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM01',2,'img/productos/tm01-2.jpg','pantalla');
INSERT INTO producto_imagen VALUES ('TM01',3,'img/productos/tm01-3.jpg','correa');
INSERT INTO producto_imagen VALUES ('TM02',1,'img/productos/tm02-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM02',2,'img/productos/tm02-2.jpg','control');
INSERT INTO producto_imagen VALUES ('TM02',3,'img/productos/tm02-3.jpg','secadores');
INSERT INTO producto_imagen VALUES ('TM03',1,'img/productos/tm03-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM03',2,'img/productos/tm03-2.jpg','lente');
INSERT INTO producto_imagen VALUES ('TM03',3,'img/productos/tm03-3.jpg','patilla');
INSERT INTO producto_imagen VALUES ('TM07',1,'img/productos/tm07-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM07',2,'img/productos/tm07-2.jpg','sensores');
INSERT INTO producto_imagen VALUES ('TM07',3,'img/productos/tm07-3.jpg','exterior');
INSERT INTO producto_imagen VALUES ('TM08',1,'img/productos/tm08-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM08',2,'img/productos/tm08-2.jpg','plantilla izquierda');
INSERT INTO producto_imagen VALUES ('TM08',3,'img/productos/tm08-3.jpg','plantilla derecha');
INSERT INTO producto_imagen VALUES ('TM09',1,'img/productos/tm09-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM09',2,'img/productos/tm09-2.jpg','botón y luz');
INSERT INTO producto_imagen VALUES ('TM09',3,'img/productos/tm09-3.jpg','mosquetón');
INSERT INTO producto_imagen VALUES ('TM10',1,'img/productos/tm10-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM10',2,'img/productos/tm10-2.jpg','tapa');
INSERT INTO producto_imagen VALUES ('TM10',3,'img/productos/tm10-3.jpg','indicador luminoso');
INSERT INTO producto_imagen VALUES ('TM11',1,'img/productos/tm11-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM11',2,'img/productos/tm11-2.jpg','pantalla');
INSERT INTO producto_imagen VALUES ('TM11',3,'img/productos/tm11-3.jpg','correa');
INSERT INTO producto_imagen VALUES ('TM12',1,'img/productos/tm12-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM12',2,'img/productos/tm12-2.jpg','sensor');
INSERT INTO producto_imagen VALUES ('TM12',3,'img/productos/tm12-3.jpg','espalda y tirantes');
INSERT INTO producto_imagen VALUES ('TM13',1,'img/productos/tm13-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM13',2,'img/productos/tm13-2.jpg','botón de encendido');
INSERT INTO producto_imagen VALUES ('TM13',3,'img/productos/tm13-3.jpg','correas');
INSERT INTO producto_imagen VALUES ('TM14',1,'img/productos/tm14-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM14',2,'img/productos/tm14-2.jpg','secadores y control');
INSERT INTO producto_imagen VALUES ('TM14',3,'img/productos/tm14-3.jpg','dentro de las zapatillas');
INSERT INTO producto_imagen VALUES ('TM15',1,'img/productos/tm15-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('TM15',2,'img/productos/tm15-2.jpg','botella');
INSERT INTO producto_imagen VALUES ('TM15',3,'img/productos/tm15-3.jpg','bolsillos y correas');
INSERT INTO producto_imagen VALUES ('AT',1,'img/productos/at-1.jpg','kit completo');
INSERT INTO producto_imagen VALUES ('AT',2,'img/productos/at-2.jpg','escalera');
INSERT INTO producto_imagen VALUES ('AT',3,'img/productos/at-3.jpg','picas, conos y bolsa');
INSERT INTO producto_imagen VALUES ('CM',1,'img/productos/cm-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('CM',2,'img/productos/cm-2.jpg','logo y peso');
INSERT INTO producto_imagen VALUES ('CM',3,'img/productos/cm-3.jpg','textura');
INSERT INTO producto_imagen VALUES ('EN07',1,'img/productos/en07-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN07',2,'img/productos/en07-2.jpg','lados de 20 y 24 pulgadas');
INSERT INTO producto_imagen VALUES ('EN07',3,'img/productos/en07-3.jpg','lado de 30 pulgadas');
INSERT INTO producto_imagen VALUES ('EN08',1,'img/productos/en08-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN08',2,'img/productos/en08-2.jpg','pedales');
INSERT INTO producto_imagen VALUES ('EN08',3,'img/productos/en08-3.jpg','riel graduado');
INSERT INTO producto_imagen VALUES ('EN09',1,'img/productos/en09-1.jpg','kit completo');
INSERT INTO producto_imagen VALUES ('EN09',2,'img/productos/en09-2.jpg','maletín y pantalla');
INSERT INTO producto_imagen VALUES ('EN09',3,'img/productos/en09-3.jpg','fotoceldas y señales');
INSERT INTO producto_imagen VALUES ('EN10',1,'img/productos/en10-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN10',2,'img/productos/en10-2.jpg','cinturón');
INSERT INTO producto_imagen VALUES ('EN10',3,'img/productos/en10-3.jpg','mosquetón');
INSERT INTO producto_imagen VALUES ('EN11',1,'img/productos/en11-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN11',2,'img/productos/en11-2.jpg','mangos');
INSERT INTO producto_imagen VALUES ('EN11',3,'img/productos/en11-3.jpg','cable');
INSERT INTO producto_imagen VALUES ('EN12',1,'img/productos/en12-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN12',2,'img/productos/en12-2.jpg','relieves');
INSERT INTO producto_imagen VALUES ('EN12',3,'img/productos/en12-3.jpg','logo');
INSERT INTO producto_imagen VALUES ('EN13',1,'img/productos/en13-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN13',2,'img/productos/en13-2.jpg','superficie');
INSERT INTO producto_imagen VALUES ('EN13',3,'img/productos/en13-3.jpg','base de madera');
INSERT INTO producto_imagen VALUES ('EN14',1,'img/productos/en14-1.jpg','kit completo');
INSERT INTO producto_imagen VALUES ('EN14',2,'img/productos/en14-2.jpg','tubos');
INSERT INTO producto_imagen VALUES ('EN14',3,'img/productos/en14-3.jpg','tobilleras y bolsa');
INSERT INTO producto_imagen VALUES ('EN15',1,'img/productos/en15-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN15',2,'img/productos/en15-2.jpg','postes y discos');
INSERT INTO producto_imagen VALUES ('EN15',3,'img/productos/en15-3.jpg','arnés y cuerda');
INSERT INTO producto_imagen VALUES ('EN16',1,'img/productos/en16-1.jpg','set completo');
INSERT INTO producto_imagen VALUES ('EN16',2,'img/productos/en16-2.jpg','una valla');
INSERT INTO producto_imagen VALUES ('EN16',3,'img/productos/en16-3.jpg','ajuste de altura');
INSERT INTO producto_imagen VALUES ('EN17',1,'img/productos/en17-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN17',2,'img/productos/en17-2.jpg','selector de peso');
INSERT INTO producto_imagen VALUES ('EN17',3,'img/productos/en17-3.jpg','discos y base');
INSERT INTO producto_imagen VALUES ('EN18',1,'img/productos/en18-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN18',2,'img/productos/en18-2.jpg','pantalla');
INSERT INTO producto_imagen VALUES ('EN18',3,'img/productos/en18-3.jpg','banda curva');
INSERT INTO producto_imagen VALUES ('EN19',1,'img/productos/en19-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN19',2,'img/productos/en19-2.jpg','cinturón');
INSERT INTO producto_imagen VALUES ('EN19',3,'img/productos/en19-3.jpg','cadena y disco');
INSERT INTO producto_imagen VALUES ('EN20',1,'img/productos/en20-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN20',2,'img/productos/en20-2.jpg','rueda');
INSERT INTO producto_imagen VALUES ('EN20',3,'img/productos/en20-3.jpg','mango');
INSERT INTO producto_imagen VALUES ('EN21',1,'img/productos/en21-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('EN21',2,'img/productos/en21-2.jpg','manómetro');
INSERT INTO producto_imagen VALUES ('EN21',3,'img/productos/en21-3.jpg','perilla de inflado');
INSERT INTO producto_imagen VALUES ('FL',1,'img/productos/fl-1.jpg','kit completo');
INSERT INTO producto_imagen VALUES ('FL',2,'img/productos/fl-2.jpg','tubos y manijas');
INSERT INTO producto_imagen VALUES ('FL',3,'img/productos/fl-3.jpg','bolsa y accesorios');
INSERT INTO producto_imagen VALUES ('PV',1,'img/productos/pv-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('PV',2,'img/productos/pv-2.jpg','bolsillos de peso');
INSERT INTO producto_imagen VALUES ('PV',3,'img/productos/pv-3.jpg','hombros y hebillas');
INSERT INTO producto_imagen VALUES ('SC',1,'img/productos/sc-1.jpg','vista principal');
INSERT INTO producto_imagen VALUES ('SC',2,'img/productos/sc-2.jpg','paracaídas');
INSERT INTO producto_imagen VALUES ('SC',3,'img/productos/sc-3.jpg','arnés');

COMMIT;

BEGIN;

--BODEGA (FRAGMENTO QUITO)
INSERT INTO bodega VALUES ('B001','SUC001','BODEGA QUICENTRO');
INSERT INTO bodega VALUES ('B002','SUC002','BODEGA EL RECREO');

--PROD_BODGA (fragmento Quito)
INSERT INTO prod_bodga VALUES ('E01','34','B001',2);
INSERT INTO prod_bodga VALUES ('E01','40','B001',4);
INSERT INTO prod_bodga VALUES ('LR','36','B001',6);
INSERT INTO prod_bodga VALUES ('LR','36.5','B001',6);
INSERT INTO prod_bodga VALUES ('LR','37','B001',6);
INSERT INTO prod_bodga VALUES ('LR','37.5','B001',6);
INSERT INTO prod_bodga VALUES ('LR','38','B001',6);
INSERT INTO prod_bodga VALUES ('LR','38.5','B001',6);
INSERT INTO prod_bodga VALUES ('LR','39','B001',6);
INSERT INTO prod_bodga VALUES ('LR','40','B001',6);
INSERT INTO prod_bodga VALUES ('OC','36','B001',6);
INSERT INTO prod_bodga VALUES ('OC','36.5','B001',6);
INSERT INTO prod_bodga VALUES ('OC','37','B001',6);
INSERT INTO prod_bodga VALUES ('OC','37.5','B001',6);
INSERT INTO prod_bodga VALUES ('OC','38','B001',6);
INSERT INTO prod_bodga VALUES ('OC','38.5','B001',6);
INSERT INTO prod_bodga VALUES ('OC','39','B001',6);
INSERT INTO prod_bodga VALUES ('OC','40','B001',6);
INSERT INTO prod_bodga VALUES ('SF','39','B001',6);
INSERT INTO prod_bodga VALUES ('SF','40','B001',6);
INSERT INTO prod_bodga VALUES ('SF','41','B001',6);
INSERT INTO prod_bodga VALUES ('SF','42','B001',6);
INSERT INTO prod_bodga VALUES ('SF','43','B001',6);
INSERT INTO prod_bodga VALUES ('SF','44','B001',6);
INSERT INTO prod_bodga VALUES ('SF','45','B001',6);
INSERT INTO prod_bodga VALUES ('TN','37','B001',6);
INSERT INTO prod_bodga VALUES ('TN','38','B001',6);
INSERT INTO prod_bodga VALUES ('TN','39','B001',6);
INSERT INTO prod_bodga VALUES ('TN','40','B001',6);
INSERT INTO prod_bodga VALUES ('TN','41','B001',6);
INSERT INTO prod_bodga VALUES ('TN','42','B001',6);
INSERT INTO prod_bodga VALUES ('TN','43','B001',6);
INSERT INTO prod_bodga VALUES ('TN','44','B001',6);
INSERT INTO prod_bodga VALUES ('TN','45','B001',6);
INSERT INTO prod_bodga VALUES ('VX','39','B001',6);
INSERT INTO prod_bodga VALUES ('VX','40','B001',6);
INSERT INTO prod_bodga VALUES ('VX','41','B001',6);
INSERT INTO prod_bodga VALUES ('VX','42','B001',6);
INSERT INTO prod_bodga VALUES ('VX','43','B001',6);
INSERT INTO prod_bodga VALUES ('VX','44','B001',6);
INSERT INTO prod_bodga VALUES ('VX','45','B001',6);
INSERT INTO prod_bodga VALUES ('ZH01','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZH01','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH01','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH01','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH01','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH01','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH01','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH02','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZH02','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH02','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH02','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH02','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH02','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH02','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH03','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZH03','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH03','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH03','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH03','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH03','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH03','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH04','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZH04','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH04','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH04','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH04','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH04','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH04','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH05','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZH05','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH05','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH05','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH05','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH05','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH05','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH06','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZH06','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH06','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH06','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH06','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH06','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH06','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH07','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZH07','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH07','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH07','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH07','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH07','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH07','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH08','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZH08','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH08','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH08','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH08','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH08','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH08','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH09','39','B001',10);
INSERT INTO prod_bodga VALUES ('ZH09','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH09','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH09','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH09','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH09','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH09','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH10','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZH10','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZH10','41','B001',4);
INSERT INTO prod_bodga VALUES ('ZH10','42','B001',4);
INSERT INTO prod_bodga VALUES ('ZH10','43','B001',4);
INSERT INTO prod_bodga VALUES ('ZH10','44','B001',4);
INSERT INTO prod_bodga VALUES ('ZH10','45','B001',4);
INSERT INTO prod_bodga VALUES ('ZH11','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZH11','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZH11','41','B001',5);
INSERT INTO prod_bodga VALUES ('ZH11','42','B001',5);
INSERT INTO prod_bodga VALUES ('ZH11','43','B001',5);
INSERT INTO prod_bodga VALUES ('ZH11','44','B001',5);
INSERT INTO prod_bodga VALUES ('ZH11','45','B001',5);
INSERT INTO prod_bodga VALUES ('ZH12','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZH12','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZH12','41','B001',5);
INSERT INTO prod_bodga VALUES ('ZH12','42','B001',5);
INSERT INTO prod_bodga VALUES ('ZH12','43','B001',5);
INSERT INTO prod_bodga VALUES ('ZH12','44','B001',5);
INSERT INTO prod_bodga VALUES ('ZH12','45','B001',5);
INSERT INTO prod_bodga VALUES ('ZH13','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZH13','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZH13','41','B001',5);
INSERT INTO prod_bodga VALUES ('ZH13','42','B001',5);
INSERT INTO prod_bodga VALUES ('ZH13','43','B001',5);
INSERT INTO prod_bodga VALUES ('ZH13','44','B001',5);
INSERT INTO prod_bodga VALUES ('ZH13','45','B001',5);
INSERT INTO prod_bodga VALUES ('ZH14','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZH14','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZH14','41','B001',5);
INSERT INTO prod_bodga VALUES ('ZH14','42','B001',5);
INSERT INTO prod_bodga VALUES ('ZH14','43','B001',5);
INSERT INTO prod_bodga VALUES ('ZH14','44','B001',5);
INSERT INTO prod_bodga VALUES ('ZH14','45','B001',5);
INSERT INTO prod_bodga VALUES ('ZH15','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZH15','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZH15','41','B001',5);
INSERT INTO prod_bodga VALUES ('ZH15','42','B001',5);
INSERT INTO prod_bodga VALUES ('ZH15','43','B001',5);
INSERT INTO prod_bodga VALUES ('ZH15','44','B001',5);
INSERT INTO prod_bodga VALUES ('ZH15','45','B001',5);
INSERT INTO prod_bodga VALUES ('ZH16','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZH16','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZH16','41','B001',5);
INSERT INTO prod_bodga VALUES ('ZH16','42','B001',5);
INSERT INTO prod_bodga VALUES ('ZH16','43','B001',5);
INSERT INTO prod_bodga VALUES ('ZH16','44','B001',5);
INSERT INTO prod_bodga VALUES ('ZH16','45','B001',5);
INSERT INTO prod_bodga VALUES ('ZH17','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZH17','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZH17','41','B001',5);
INSERT INTO prod_bodga VALUES ('ZH17','42','B001',5);
INSERT INTO prod_bodga VALUES ('ZH17','43','B001',5);
INSERT INTO prod_bodga VALUES ('ZH17','44','B001',5);
INSERT INTO prod_bodga VALUES ('ZH17','45','B001',5);
INSERT INTO prod_bodga VALUES ('ZH18','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZH18','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZH18','41','B001',5);
INSERT INTO prod_bodga VALUES ('ZH18','42','B001',5);
INSERT INTO prod_bodga VALUES ('ZH18','43','B001',5);
INSERT INTO prod_bodga VALUES ('ZH18','44','B001',5);
INSERT INTO prod_bodga VALUES ('ZH18','45','B001',5);
INSERT INTO prod_bodga VALUES ('ZM01','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM01','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM01','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM01','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM01','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM01','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM01','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM01','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM02','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM02','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM02','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM02','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM02','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM02','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM02','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM02','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM03','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM03','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM03','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM03','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM03','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM03','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM03','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM03','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM04','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM04','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM04','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM04','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM04','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM04','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM04','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM04','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM05','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM05','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM05','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM05','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM05','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM05','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM05','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM05','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM06','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM06','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM06','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM06','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM06','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM06','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM06','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM06','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM07','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM07','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM07','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM07','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM07','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM07','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM07','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM07','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM08','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM08','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM08','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM08','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM08','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM08','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM08','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM08','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM09','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM09','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM09','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM09','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM09','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM09','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM09','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM09','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM10','36','B001',4);
INSERT INTO prod_bodga VALUES ('ZM10','36.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM10','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM10','37.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM10','38','B001',4);
INSERT INTO prod_bodga VALUES ('ZM10','38.5','B001',4);
INSERT INTO prod_bodga VALUES ('ZM10','39','B001',4);
INSERT INTO prod_bodga VALUES ('ZM10','40','B001',4);
INSERT INTO prod_bodga VALUES ('ZM11','36','B001',5);
INSERT INTO prod_bodga VALUES ('ZM11','36.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM11','37','B001',5);
INSERT INTO prod_bodga VALUES ('ZM11','37.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM11','38','B001',5);
INSERT INTO prod_bodga VALUES ('ZM11','38.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM11','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZM11','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZM12','36','B001',5);
INSERT INTO prod_bodga VALUES ('ZM12','36.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM12','37','B001',5);
INSERT INTO prod_bodga VALUES ('ZM12','37.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM12','38','B001',5);
INSERT INTO prod_bodga VALUES ('ZM12','38.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM12','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZM12','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZM13','36','B001',5);
INSERT INTO prod_bodga VALUES ('ZM13','36.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM13','37','B001',5);
INSERT INTO prod_bodga VALUES ('ZM13','37.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM13','38','B001',5);
INSERT INTO prod_bodga VALUES ('ZM13','38.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM13','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZM13','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZM14','36','B001',5);
INSERT INTO prod_bodga VALUES ('ZM14','36.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM14','37','B001',5);
INSERT INTO prod_bodga VALUES ('ZM14','37.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM14','38','B001',5);
INSERT INTO prod_bodga VALUES ('ZM14','38.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM14','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZM14','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZM15','36','B001',5);
INSERT INTO prod_bodga VALUES ('ZM15','36.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM15','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM15','37.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM15','38','B001',5);
INSERT INTO prod_bodga VALUES ('ZM15','38.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM15','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZM15','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZM16','36','B001',5);
INSERT INTO prod_bodga VALUES ('ZM16','36.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM16','37','B001',5);
INSERT INTO prod_bodga VALUES ('ZM16','37.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM16','38','B001',5);
INSERT INTO prod_bodga VALUES ('ZM16','38.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM16','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZM16','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZM17','36','B001',5);
INSERT INTO prod_bodga VALUES ('ZM17','36.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM17','37','B001',5);
INSERT INTO prod_bodga VALUES ('ZM17','37.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM17','38','B001',5);
INSERT INTO prod_bodga VALUES ('ZM17','38.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM17','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZM17','40','B001',5);
INSERT INTO prod_bodga VALUES ('ZM18','36','B001',5);
INSERT INTO prod_bodga VALUES ('ZM18','36.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM18','37','B001',4);
INSERT INTO prod_bodga VALUES ('ZM18','37.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM18','38','B001',5);
INSERT INTO prod_bodga VALUES ('ZM18','38.5','B001',5);
INSERT INTO prod_bodga VALUES ('ZM18','39','B001',5);
INSERT INTO prod_bodga VALUES ('ZM18','40','B001',5);
INSERT INTO prod_bodga VALUES ('AU','U','B001',12);
INSERT INTO prod_bodga VALUES ('CB','U','B001',12);
INSERT INTO prod_bodga VALUES ('HB','U','B001',12);
INSERT INTO prod_bodga VALUES ('PT','U','B001',12);
INSERT INTO prod_bodga VALUES ('SA','U','B001',12);
INSERT INTO prod_bodga VALUES ('SP','U','B001',12);
INSERT INTO prod_bodga VALUES ('TH02','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH03','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH05','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH07','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH08','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH09','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH10','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH11','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH12','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH14','U','B001',8);
INSERT INTO prod_bodga VALUES ('TH15','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM01','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM02','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM03','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM07','U','B001',14);
INSERT INTO prod_bodga VALUES ('TM08','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM09','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM10','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM11','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM12','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM13','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM14','U','B001',8);
INSERT INTO prod_bodga VALUES ('TM15','U','B001',8);
INSERT INTO prod_bodga VALUES ('AT','U','B001',12);
INSERT INTO prod_bodga VALUES ('CM','U','B001',12);
INSERT INTO prod_bodga VALUES ('EN07','U','B001',8);
INSERT INTO prod_bodga VALUES ('EN08','U','B001',8);
INSERT INTO prod_bodga VALUES ('EN09','U','B001',8);
INSERT INTO prod_bodga VALUES ('EN10','U','B001',7);
INSERT INTO prod_bodga VALUES ('EN11','U','B001',7);
INSERT INTO prod_bodga VALUES ('EN12','U','B001',8);
INSERT INTO prod_bodga VALUES ('EN13','U','B001',8);
INSERT INTO prod_bodga VALUES ('EN14','U','B001',8);
INSERT INTO prod_bodga VALUES ('EN15','U','B001',8);
INSERT INTO prod_bodga VALUES ('EN16','U','B001',5);
INSERT INTO prod_bodga VALUES ('EN17','U','B001',4);
INSERT INTO prod_bodga VALUES ('EN18','U','B001',4);
INSERT INTO prod_bodga VALUES ('EN19','U','B001',4);
INSERT INTO prod_bodga VALUES ('EN20','U','B001',4);
INSERT INTO prod_bodga VALUES ('EN21','U','B001',4);
INSERT INTO prod_bodga VALUES ('FL','U','B001',12);
INSERT INTO prod_bodga VALUES ('PV','U','B001',12);
INSERT INTO prod_bodga VALUES ('SC','U','B001',12);
INSERT INTO prod_bodga VALUES ('E01','34','B002',2);
INSERT INTO prod_bodga VALUES ('E01','40','B002',3);
INSERT INTO prod_bodga VALUES ('LR','36','B002',5);
INSERT INTO prod_bodga VALUES ('LR','36.5','B002',5);
INSERT INTO prod_bodga VALUES ('LR','37','B002',5);
INSERT INTO prod_bodga VALUES ('LR','37.5','B002',5);
INSERT INTO prod_bodga VALUES ('LR','38','B002',5);
INSERT INTO prod_bodga VALUES ('LR','38.5','B002',5);
INSERT INTO prod_bodga VALUES ('LR','39','B002',5);
INSERT INTO prod_bodga VALUES ('LR','40','B002',5);
INSERT INTO prod_bodga VALUES ('OC','36','B002',5);
INSERT INTO prod_bodga VALUES ('OC','36.5','B002',5);
INSERT INTO prod_bodga VALUES ('OC','37','B002',5);
INSERT INTO prod_bodga VALUES ('OC','37.5','B002',5);
INSERT INTO prod_bodga VALUES ('OC','38','B002',5);
INSERT INTO prod_bodga VALUES ('OC','38.5','B002',5);
INSERT INTO prod_bodga VALUES ('OC','39','B002',5);
INSERT INTO prod_bodga VALUES ('OC','40','B002',5);
INSERT INTO prod_bodga VALUES ('SF','39','B002',5);
INSERT INTO prod_bodga VALUES ('SF','40','B002',5);
INSERT INTO prod_bodga VALUES ('SF','41','B002',5);
INSERT INTO prod_bodga VALUES ('SF','42','B002',4);
INSERT INTO prod_bodga VALUES ('SF','43','B002',5);
INSERT INTO prod_bodga VALUES ('SF','44','B002',5);
INSERT INTO prod_bodga VALUES ('SF','45','B002',5);
INSERT INTO prod_bodga VALUES ('TN','37','B002',5);
INSERT INTO prod_bodga VALUES ('TN','38','B002',5);
INSERT INTO prod_bodga VALUES ('TN','39','B002',5);
INSERT INTO prod_bodga VALUES ('TN','40','B002',5);
INSERT INTO prod_bodga VALUES ('TN','41','B002',5);
INSERT INTO prod_bodga VALUES ('TN','42','B002',5);
INSERT INTO prod_bodga VALUES ('TN','43','B002',5);
INSERT INTO prod_bodga VALUES ('TN','44','B002',5);
INSERT INTO prod_bodga VALUES ('TN','45','B002',5);
INSERT INTO prod_bodga VALUES ('VX','39','B002',5);
INSERT INTO prod_bodga VALUES ('VX','40','B002',5);
INSERT INTO prod_bodga VALUES ('VX','41','B002',5);
INSERT INTO prod_bodga VALUES ('VX','42','B002',5);
INSERT INTO prod_bodga VALUES ('VX','43','B002',5);
INSERT INTO prod_bodga VALUES ('VX','44','B002',5);
INSERT INTO prod_bodga VALUES ('VX','45','B002',5);
INSERT INTO prod_bodga VALUES ('ZH01','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZH01','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH01','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH01','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH01','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH01','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH01','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH02','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZH02','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH02','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH02','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH02','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH02','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH02','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH03','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZH03','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH03','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH03','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH03','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH03','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH03','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH04','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZH04','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH04','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH04','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH04','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH04','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH04','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH05','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZH05','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH05','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH05','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH05','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH05','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH05','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH06','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZH06','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH06','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH06','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH06','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH06','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH06','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH07','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZH07','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH07','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH07','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH07','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH07','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH07','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH08','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZH08','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH08','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH08','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH08','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH08','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH08','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH09','39','B002',8);
INSERT INTO prod_bodga VALUES ('ZH09','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH09','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH09','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH09','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH09','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH09','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH10','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZH10','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZH10','41','B002',3);
INSERT INTO prod_bodga VALUES ('ZH10','42','B002',3);
INSERT INTO prod_bodga VALUES ('ZH10','43','B002',3);
INSERT INTO prod_bodga VALUES ('ZH10','44','B002',3);
INSERT INTO prod_bodga VALUES ('ZH10','45','B002',3);
INSERT INTO prod_bodga VALUES ('ZH11','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZH11','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZH11','41','B002',4);
INSERT INTO prod_bodga VALUES ('ZH11','42','B002',4);
INSERT INTO prod_bodga VALUES ('ZH11','43','B002',4);
INSERT INTO prod_bodga VALUES ('ZH11','44','B002',4);
INSERT INTO prod_bodga VALUES ('ZH11','45','B002',4);
INSERT INTO prod_bodga VALUES ('ZH12','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZH12','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZH12','41','B002',4);
INSERT INTO prod_bodga VALUES ('ZH12','42','B002',4);
INSERT INTO prod_bodga VALUES ('ZH12','43','B002',4);
INSERT INTO prod_bodga VALUES ('ZH12','44','B002',4);
INSERT INTO prod_bodga VALUES ('ZH12','45','B002',4);
INSERT INTO prod_bodga VALUES ('ZH13','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZH13','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZH13','41','B002',4);
INSERT INTO prod_bodga VALUES ('ZH13','42','B002',4);
INSERT INTO prod_bodga VALUES ('ZH13','43','B002',4);
INSERT INTO prod_bodga VALUES ('ZH13','44','B002',4);
INSERT INTO prod_bodga VALUES ('ZH13','45','B002',4);
INSERT INTO prod_bodga VALUES ('ZH14','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZH14','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZH14','41','B002',4);
INSERT INTO prod_bodga VALUES ('ZH14','42','B002',4);
INSERT INTO prod_bodga VALUES ('ZH14','43','B002',4);
INSERT INTO prod_bodga VALUES ('ZH14','44','B002',4);
INSERT INTO prod_bodga VALUES ('ZH14','45','B002',4);
INSERT INTO prod_bodga VALUES ('ZH15','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZH15','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZH15','41','B002',4);
INSERT INTO prod_bodga VALUES ('ZH15','42','B002',4);
INSERT INTO prod_bodga VALUES ('ZH15','43','B002',4);
INSERT INTO prod_bodga VALUES ('ZH15','44','B002',4);
INSERT INTO prod_bodga VALUES ('ZH15','45','B002',4);
INSERT INTO prod_bodga VALUES ('ZH16','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZH16','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZH16','41','B002',4);
INSERT INTO prod_bodga VALUES ('ZH16','42','B002',4);
INSERT INTO prod_bodga VALUES ('ZH16','43','B002',4);
INSERT INTO prod_bodga VALUES ('ZH16','44','B002',4);
INSERT INTO prod_bodga VALUES ('ZH16','45','B002',4);
INSERT INTO prod_bodga VALUES ('ZH17','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZH17','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZH17','41','B002',4);
INSERT INTO prod_bodga VALUES ('ZH17','42','B002',4);
INSERT INTO prod_bodga VALUES ('ZH17','43','B002',4);
INSERT INTO prod_bodga VALUES ('ZH17','44','B002',4);
INSERT INTO prod_bodga VALUES ('ZH17','45','B002',4);
INSERT INTO prod_bodga VALUES ('ZH18','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZH18','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZH18','41','B002',4);
INSERT INTO prod_bodga VALUES ('ZH18','42','B002',4);
INSERT INTO prod_bodga VALUES ('ZH18','43','B002',4);
INSERT INTO prod_bodga VALUES ('ZH18','44','B002',4);
INSERT INTO prod_bodga VALUES ('ZH18','45','B002',4);
INSERT INTO prod_bodga VALUES ('ZM01','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM01','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM01','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM01','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM01','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM01','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM01','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM01','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM02','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM02','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM02','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM02','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM02','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM02','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM02','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM02','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM03','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM03','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM03','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM03','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM03','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM03','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM03','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM03','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM04','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM04','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM04','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM04','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM04','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM04','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM04','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM04','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM05','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM05','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM05','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM05','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM05','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM05','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM05','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM05','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM06','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM06','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM06','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM06','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM06','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM06','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM06','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM06','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM07','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM07','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM07','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM07','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM07','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM07','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM07','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM07','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM08','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM08','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM08','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM08','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM08','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM08','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM08','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM08','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM09','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM09','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM09','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM09','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM09','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM09','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM09','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM09','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM10','36','B002',3);
INSERT INTO prod_bodga VALUES ('ZM10','36.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM10','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM10','37.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM10','38','B002',3);
INSERT INTO prod_bodga VALUES ('ZM10','38.5','B002',3);
INSERT INTO prod_bodga VALUES ('ZM10','39','B002',3);
INSERT INTO prod_bodga VALUES ('ZM10','40','B002',3);
INSERT INTO prod_bodga VALUES ('ZM11','36','B002',4);
INSERT INTO prod_bodga VALUES ('ZM11','36.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM11','37','B002',4);
INSERT INTO prod_bodga VALUES ('ZM11','37.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM11','38','B002',4);
INSERT INTO prod_bodga VALUES ('ZM11','38.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM11','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZM11','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZM12','36','B002',4);
INSERT INTO prod_bodga VALUES ('ZM12','36.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM12','37','B002',4);
INSERT INTO prod_bodga VALUES ('ZM12','37.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM12','38','B002',4);
INSERT INTO prod_bodga VALUES ('ZM12','38.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM12','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZM12','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZM13','36','B002',4);
INSERT INTO prod_bodga VALUES ('ZM13','36.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM13','37','B002',4);
INSERT INTO prod_bodga VALUES ('ZM13','37.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM13','38','B002',4);
INSERT INTO prod_bodga VALUES ('ZM13','38.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM13','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZM13','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZM14','36','B002',4);
INSERT INTO prod_bodga VALUES ('ZM14','36.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM14','37','B002',4);
INSERT INTO prod_bodga VALUES ('ZM14','37.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM14','38','B002',4);
INSERT INTO prod_bodga VALUES ('ZM14','38.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM14','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZM14','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZM15','36','B002',4);
INSERT INTO prod_bodga VALUES ('ZM15','36.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM15','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM15','37.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM15','38','B002',4);
INSERT INTO prod_bodga VALUES ('ZM15','38.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM15','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZM15','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZM16','36','B002',4);
INSERT INTO prod_bodga VALUES ('ZM16','36.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM16','37','B002',4);
INSERT INTO prod_bodga VALUES ('ZM16','37.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM16','38','B002',4);
INSERT INTO prod_bodga VALUES ('ZM16','38.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM16','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZM16','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZM17','36','B002',4);
INSERT INTO prod_bodga VALUES ('ZM17','36.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM17','37','B002',4);
INSERT INTO prod_bodga VALUES ('ZM17','37.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM17','38','B002',4);
INSERT INTO prod_bodga VALUES ('ZM17','38.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM17','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZM17','40','B002',4);
INSERT INTO prod_bodga VALUES ('ZM18','36','B002',4);
INSERT INTO prod_bodga VALUES ('ZM18','36.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM18','37','B002',3);
INSERT INTO prod_bodga VALUES ('ZM18','37.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM18','38','B002',4);
INSERT INTO prod_bodga VALUES ('ZM18','38.5','B002',4);
INSERT INTO prod_bodga VALUES ('ZM18','39','B002',4);
INSERT INTO prod_bodga VALUES ('ZM18','40','B002',4);
INSERT INTO prod_bodga VALUES ('AU','U','B002',9);
INSERT INTO prod_bodga VALUES ('CB','U','B002',9);
INSERT INTO prod_bodga VALUES ('HB','U','B002',9);
INSERT INTO prod_bodga VALUES ('PT','U','B002',9);
INSERT INTO prod_bodga VALUES ('SA','U','B002',9);
INSERT INTO prod_bodga VALUES ('SP','U','B002',9);
INSERT INTO prod_bodga VALUES ('TH02','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH03','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH05','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH07','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH08','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH09','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH10','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH11','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH12','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH14','U','B002',6);
INSERT INTO prod_bodga VALUES ('TH15','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM01','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM02','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM03','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM07','U','B002',11);
INSERT INTO prod_bodga VALUES ('TM08','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM09','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM10','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM11','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM12','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM13','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM14','U','B002',6);
INSERT INTO prod_bodga VALUES ('TM15','U','B002',6);
INSERT INTO prod_bodga VALUES ('AT','U','B002',9);
INSERT INTO prod_bodga VALUES ('CM','U','B002',9);
INSERT INTO prod_bodga VALUES ('EN07','U','B002',6);
INSERT INTO prod_bodga VALUES ('EN08','U','B002',6);
INSERT INTO prod_bodga VALUES ('EN09','U','B002',6);
INSERT INTO prod_bodga VALUES ('EN10','U','B002',5);
INSERT INTO prod_bodga VALUES ('EN11','U','B002',5);
INSERT INTO prod_bodga VALUES ('EN12','U','B002',6);
INSERT INTO prod_bodga VALUES ('EN13','U','B002',6);
INSERT INTO prod_bodga VALUES ('EN14','U','B002',6);
INSERT INTO prod_bodga VALUES ('EN15','U','B002',6);
INSERT INTO prod_bodga VALUES ('EN16','U','B002',4);
INSERT INTO prod_bodga VALUES ('EN17','U','B002',3);
INSERT INTO prod_bodga VALUES ('EN18','U','B002',3);
INSERT INTO prod_bodga VALUES ('EN19','U','B002',3);
INSERT INTO prod_bodga VALUES ('EN20','U','B002',3);
INSERT INTO prod_bodga VALUES ('EN21','U','B002',3);
INSERT INTO prod_bodga VALUES ('FL','U','B002',9);
INSERT INTO prod_bodga VALUES ('PV','U','B002',9);
INSERT INTO prod_bodga VALUES ('SC','U','B002',9);

--KARDEX: ingreso inicial de la mercadería en cada bodega de Quito
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','E01','34','INGRESO',2,0,2);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','E01','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','LR','36','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','LR','36.5','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','LR','37','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','LR','37.5','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','LR','38','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','LR','38.5','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','LR','39','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','LR','40','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','OC','36','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','OC','36.5','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','OC','37','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','OC','37.5','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','OC','38','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','OC','38.5','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','OC','39','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','OC','40','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SF','39','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SF','40','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SF','41','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SF','42','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SF','43','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SF','44','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SF','45','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TN','37','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TN','38','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TN','39','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TN','40','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TN','41','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TN','42','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TN','43','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TN','44','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TN','45','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','VX','39','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','VX','40','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','VX','41','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','VX','42','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','VX','43','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','VX','44','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','VX','45','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH01','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH01','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH01','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH01','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH01','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH01','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH01','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH02','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH02','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH02','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH02','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH02','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH02','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH02','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH03','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH03','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH03','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH03','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH03','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH03','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH03','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH04','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH04','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH04','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH04','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH04','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH04','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH04','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH05','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH05','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH05','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH05','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH05','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH05','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH05','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH06','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH06','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH06','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH06','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH06','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH06','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH06','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH07','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH07','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH07','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH07','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH07','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH07','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH07','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH08','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH08','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH08','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH08','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH08','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH08','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH08','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH09','39','INGRESO',10,0,10);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH09','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH09','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH09','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH09','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH09','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH09','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH10','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH10','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH10','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH10','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH10','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH10','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH10','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH11','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH11','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH11','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH11','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH11','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH11','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH11','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH12','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH12','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH12','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH12','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH12','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH12','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH12','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH13','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH13','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH13','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH13','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH13','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH13','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH13','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH14','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH14','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH14','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH14','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH14','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH14','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH14','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH15','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH15','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH15','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH15','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH15','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH15','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH15','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH16','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH16','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH16','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH16','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH16','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH16','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH16','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH17','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH17','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH17','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH17','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH17','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH17','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH17','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH18','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH18','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH18','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH18','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH18','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH18','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZH18','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM01','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM01','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM01','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM01','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM01','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM01','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM01','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM01','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM02','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM02','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM02','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM02','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM02','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM02','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM02','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM02','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM03','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM03','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM03','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM03','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM03','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM03','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM03','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM03','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM04','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM04','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM04','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM04','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM04','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM04','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM04','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM04','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM05','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM05','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM05','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM05','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM05','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM05','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM05','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM05','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM06','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM06','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM06','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM06','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM06','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM06','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM06','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM06','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM07','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM07','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM07','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM07','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM07','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM07','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM07','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM07','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM08','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM08','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM08','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM08','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM08','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM08','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM08','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM08','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM09','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM09','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM09','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM09','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM09','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM09','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM09','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM09','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM10','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM10','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM10','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM10','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM10','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM10','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM10','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM10','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM11','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM11','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM11','37','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM11','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM11','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM11','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM11','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM11','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM12','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM12','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM12','37','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM12','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM12','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM12','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM12','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM12','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM13','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM13','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM13','37','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM13','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM13','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM13','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM13','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM13','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM14','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM14','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM14','37','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM14','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM14','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM14','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM14','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM14','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM15','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM15','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM15','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM15','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM15','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM15','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM15','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM15','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM16','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM16','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM16','37','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM16','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM16','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM16','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM16','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM16','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM17','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM17','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM17','37','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM17','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM17','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM17','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM17','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM17','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM18','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM18','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM18','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM18','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM18','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM18','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM18','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','ZM18','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','AU','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','CB','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','HB','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','PT','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SA','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SP','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH02','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH03','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH05','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH07','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH08','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH09','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH10','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH11','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH12','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH14','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TH15','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM01','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM02','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM03','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM07','U','INGRESO',14,0,14);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM08','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM09','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM10','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM11','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM12','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM13','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM14','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','TM15','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','AT','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','CM','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN07','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN08','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN09','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN10','U','INGRESO',7,0,7);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN11','U','INGRESO',7,0,7);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN12','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN13','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN14','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN15','U','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN16','U','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN17','U','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN18','U','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN19','U','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN20','U','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','EN21','U','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','FL','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','PV','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B001','SC','U','INGRESO',12,0,12);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','E01','34','INGRESO',2,0,2);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','E01','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','LR','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','LR','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','LR','37','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','LR','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','LR','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','LR','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','LR','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','LR','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','OC','36','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','OC','36.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','OC','37','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','OC','37.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','OC','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','OC','38.5','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','OC','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','OC','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SF','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SF','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SF','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SF','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SF','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SF','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SF','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TN','37','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TN','38','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TN','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TN','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TN','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TN','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TN','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TN','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TN','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','VX','39','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','VX','40','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','VX','41','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','VX','42','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','VX','43','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','VX','44','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','VX','45','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH01','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH01','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH01','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH01','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH01','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH01','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH01','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH02','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH02','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH02','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH02','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH02','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH02','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH02','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH03','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH03','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH03','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH03','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH03','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH03','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH03','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH04','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH04','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH04','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH04','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH04','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH04','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH04','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH05','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH05','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH05','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH05','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH05','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH05','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH05','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH06','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH06','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH06','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH06','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH06','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH06','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH06','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH07','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH07','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH07','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH07','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH07','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH07','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH07','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH08','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH08','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH08','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH08','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH08','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH08','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH08','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH09','39','INGRESO',8,0,8);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH09','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH09','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH09','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH09','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH09','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH09','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH10','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH10','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH10','41','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH10','42','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH10','43','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH10','44','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH10','45','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH11','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH11','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH11','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH11','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH11','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH11','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH11','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH12','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH12','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH12','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH12','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH12','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH12','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH12','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH13','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH13','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH13','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH13','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH13','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH13','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH13','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH14','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH14','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH14','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH14','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH14','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH14','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH14','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH15','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH15','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH15','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH15','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH15','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH15','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH15','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH16','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH16','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH16','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH16','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH16','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH16','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH16','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH17','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH17','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH17','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH17','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH17','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH17','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH17','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH18','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH18','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH18','41','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH18','42','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH18','43','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH18','44','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZH18','45','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM01','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM01','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM01','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM01','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM01','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM01','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM01','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM01','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM02','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM02','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM02','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM02','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM02','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM02','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM02','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM02','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM03','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM03','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM03','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM03','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM03','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM03','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM03','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM03','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM04','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM04','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM04','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM04','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM04','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM04','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM04','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM04','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM05','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM05','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM05','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM05','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM05','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM05','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM05','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM05','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM06','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM06','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM06','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM06','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM06','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM06','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM06','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM06','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM07','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM07','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM07','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM07','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM07','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM07','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM07','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM07','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM08','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM08','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM08','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM08','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM08','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM08','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM08','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM08','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM09','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM09','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM09','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM09','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM09','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM09','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM09','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM09','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM10','36','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM10','36.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM10','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM10','37.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM10','38','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM10','38.5','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM10','39','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM10','40','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM11','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM11','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM11','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM11','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM11','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM11','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM11','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM11','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM12','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM12','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM12','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM12','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM12','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM12','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM12','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM12','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM13','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM13','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM13','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM13','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM13','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM13','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM13','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM13','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM14','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM14','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM14','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM14','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM14','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM14','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM14','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM14','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM15','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM15','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM15','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM15','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM15','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM15','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM15','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM15','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM16','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM16','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM16','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM16','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM16','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM16','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM16','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM16','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM17','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM17','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM17','37','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM17','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM17','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM17','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM17','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM17','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM18','36','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM18','36.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM18','37','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM18','37.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM18','38','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM18','38.5','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM18','39','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','ZM18','40','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','AU','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','CB','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','HB','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','PT','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SA','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SP','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH02','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH03','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH05','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH07','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH08','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH09','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH10','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH11','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH12','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH14','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TH15','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM01','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM02','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM03','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM07','U','INGRESO',11,0,11);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM08','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM09','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM10','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM11','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM12','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM13','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM14','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','TM15','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','AT','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','CM','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN07','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN08','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN09','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN10','U','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN11','U','INGRESO',5,0,5);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN12','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN13','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN14','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN15','U','INGRESO',6,0,6);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN16','U','INGRESO',4,0,4);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN17','U','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN18','U','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN19','U','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN20','U','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','EN21','U','INGRESO',3,0,3);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','FL','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','PV','U','INGRESO',9,0,9);
INSERT INTO kardex (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO) VALUES ('B002','SC','U','INGRESO',9,0,9);

COMMIT;

/* Comprobación */
SELECT 'PRODUCTO' tabla, COUNT(*) FROM producto UNION ALL
SELECT 'PRODUCTO_TALLA', COUNT(*) FROM producto_talla UNION ALL
SELECT 'PRODUCTO_IMAGEN', COUNT(*) FROM producto_imagen UNION ALL
SELECT 'PROD_BODGA (Quito)', COUNT(*) FROM prod_bodga UNION ALL
SELECT 'KARDEX (Quito)', COUNT(*) FROM kardex;
