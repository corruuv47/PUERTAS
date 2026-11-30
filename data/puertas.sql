-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 30-11-2026 a las 20:55:34
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `puertas`
--
DROP DATABASE IF EXISTS `puertas`;
CREATE DATABASE IF NOT EXISTS `puertas` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `puertas`;

DELIMITER $$
--
-- Procedimientos
--
DROP PROCEDURE IF EXISTS `sp_GuardarPartida`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_GuardarPartida` (IN `pHab` INT, IN `pOro` INT, IN `pDuracion` INT, IN `pVictoria` BOOLEAN, IN `pCausa` VARCHAR(20), OUT `pCodigo` INT)   BEGIN
  INSERT INTO Partidas (Fecha, HabAlcanzada, OroJuntado, Duracion, Victoria, CausaMuerte)
  VALUES (NOW(), pHab, pOro, pDuracion, pVictoria, pCausa);
  SET pCodigo = LAST_INSERT_ID();
END$$

DROP PROCEDURE IF EXISTS `sp_RegistrarCompra`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_RegistrarCompra` (IN `pPartida` INT, IN `pItem` VARCHAR(20))   BEGIN
  INSERT INTO Compras (Partida, Item) VALUES (pPartida, pItem);
END$$

DROP PROCEDURE IF EXISTS `sp_RegistrarEncuentro`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_RegistrarEncuentro` (IN `pPartida` INT, IN `pEntidad` VARCHAR(20), IN `pPuerta` INT, IN `pResultado` VARCHAR(10))   BEGIN
  INSERT INTO Encuentros (Partida, Entidad, Puerta, Resultado)
  VALUES (pPartida, pEntidad, pPuerta, pResultado);
END$$

DROP PROCEDURE IF EXISTS `sp_RegistrarHallazgo`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_RegistrarHallazgo` (IN `pPartida` INT, IN `pItem` VARCHAR(20), IN `pCantidad` INT, IN `pOrigen` VARCHAR(5), IN `pPuerta` INT)   BEGIN
  INSERT INTO Hallazgos (Partida, Item, Cantidad, Origen, Puerta)
  VALUES (pPartida, pItem, pCantidad, pOrigen, pPuerta);
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `compras`
--

DROP TABLE IF EXISTS `compras`;
CREATE TABLE `compras` (
  `ID_Compra` int(11) NOT NULL,
  `Partida` int(11) NOT NULL,
  `Item` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `encuentros`
--

DROP TABLE IF EXISTS `encuentros`;
CREATE TABLE `encuentros` (
  `ID_Encuentro` int(11) NOT NULL,
  `Partida` int(11) NOT NULL,
  `Entidad` varchar(20) NOT NULL,
  `Puerta` int(11) NOT NULL,
  `Resultado` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `entidades`
--

DROP TABLE IF EXISTS `entidades`;
CREATE TABLE `entidades` (
  `Nombre` varchar(20) NOT NULL,
  `Damage` int(11) NOT NULL,
  `Descripcion` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `entidades`
--

INSERT INTO `entidades` (`Nombre`, `Damage`, `Descripcion`) VALUES
('Dupe', 35, 'Acordarse del número de puerta y entrar en la puerta correcta'),
('Figure', 100, 'Caminar agachado y no hacer ruido'),
('Hide', 35, 'No estar mucho tiempo en el armario'),
('Ninguna', 0, 'Es solo por si ganaste, así que GG'),
('Rush', 100, 'Esconderte en el armario cuando veas un ! sobre vos'),
('Screech', 35, 'Reaccionar en el momento indicado para espantarlo'),
('Timothy', 5, 'Es suerte, suena muy gracioso el patito jajaj');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `hallazgos`
--

DROP TABLE IF EXISTS `hallazgos`;
CREATE TABLE `hallazgos` (
  `ID_Hallazgo` int(11) NOT NULL,
  `Partida` int(11) NOT NULL,
  `Item` varchar(20) NOT NULL,
  `Cantidad` int(11) NOT NULL DEFAULT 1,
  `Origen` enum('CAJON','COFRE') NOT NULL,
  `Puerta` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `items`
--

DROP TABLE IF EXISTS `items`;
CREATE TABLE `items` (
  `Nombre` varchar(20) NOT NULL,
  `Precio` int(11) NOT NULL,
  `Utilidad` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `items`
--

INSERT INTO `items` (`Nombre`, `Precio`, `Utilidad`) VALUES
('Curita', 0, 'Te cura automaticamente 10 HP'),
('Encendedor', 150, 'Alumbra un poquito tu alrededor'),
('Ganzua', 50, 'Podes abrir un cofre o un candado. Cada ganzua tiene un solo uso'),
('Linterna', 200, 'Ilumina hacia la dirección que miras. Requiere pila'),
('Oro', 0, 'Junta monedas para luego comprar items en la tienda'),
('Pila', 0, 'Carga la linterna al máximo, solo si la tenes'),
('Stamina', 100, 'Correrás por 10 segundos. Cada stamina tiene un solo uso');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `partidas`
--

DROP TABLE IF EXISTS `partidas`;
CREATE TABLE `partidas` (
  `Codigo_Partida` int(11) NOT NULL,
  `Fecha` datetime NOT NULL,
  `HabAlcanzada` int(11) NOT NULL,
  `OroJuntado` int(11) NOT NULL,
  `Duracion` int(11) NOT NULL,
  `Victoria` tinyint(1) NOT NULL,
  `CausaMuerte` varchar(20) NOT NULL DEFAULT 'Ninguna'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `resultados`
--

DROP TABLE IF EXISTS `resultados`;
CREATE TABLE `resultados` (
  `Nombre` varchar(10) NOT NULL,
  `Descripcion` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `resultados`
--

INSERT INTO `resultados` (`Nombre`, `Descripcion`) VALUES
('EXITOSO', 'La entidad fue evitada con éxito'),
('FALLIDO', 'La entidad te atacó con éxito');

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vestadisticasgenerales`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vestadisticasgenerales`;
CREATE TABLE `vestadisticasgenerales` (
`Partidas` bigint(21)
,`Victorias` decimal(25,0)
,`Derrotas` decimal(23,0)
,`MejorHabitacion` int(11)
,`OroTotal` decimal(32,0)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vevitadasporentidad`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vevitadasporentidad`;
CREATE TABLE `vevitadasporentidad` (
`Entidad` varchar(20)
,`Evitadas` decimal(23,0)
,`Fallidas` decimal(23,0)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vitemshallados`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vitemshallados`;
CREATE TABLE `vitemshallados` (
`Item` varchar(20)
,`Total` decimal(32,0)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vmuertesporentidad`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vmuertesporentidad`;
CREATE TABLE `vmuertesporentidad` (
`Entidad` varchar(20)
,`Muertes` bigint(21)
);

-- --------------------------------------------------------

--
-- Estructura para la vista `vestadisticasgenerales`
--
DROP TABLE IF EXISTS `vestadisticasgenerales`;

DROP VIEW IF EXISTS `vestadisticasgenerales`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vestadisticasgenerales`  AS SELECT count(0) AS `Partidas`, coalesce(sum(`partidas`.`Victoria`),0) AS `Victorias`, coalesce(sum(`partidas`.`Victoria` = 0),0) AS `Derrotas`, coalesce(max(`partidas`.`HabAlcanzada`),0) AS `MejorHabitacion`, coalesce(sum(`partidas`.`OroJuntado`),0) AS `OroTotal` FROM `partidas` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vevitadasporentidad`
--
DROP TABLE IF EXISTS `vevitadasporentidad`;

DROP VIEW IF EXISTS `vevitadasporentidad`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vevitadasporentidad`  AS SELECT `e`.`Nombre` AS `Entidad`, coalesce(sum(`x`.`Resultado` = 'EXITOSO'),0) AS `Evitadas`, coalesce(sum(`x`.`Resultado` = 'FALLIDO'),0) AS `Fallidas` FROM (`entidades` `e` left join `encuentros` `x` on(`x`.`Entidad` = `e`.`Nombre`)) WHERE `e`.`Nombre` <> 'Ninguna' GROUP BY `e`.`Nombre` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vitemshallados`
--
DROP TABLE IF EXISTS `vitemshallados`;

DROP VIEW IF EXISTS `vitemshallados`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vitemshallados`  AS SELECT `hallazgos`.`Item` AS `Item`, sum(`hallazgos`.`Cantidad`) AS `Total` FROM `hallazgos` GROUP BY `hallazgos`.`Item` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vmuertesporentidad`
--
DROP TABLE IF EXISTS `vmuertesporentidad`;

DROP VIEW IF EXISTS `vmuertesporentidad`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vmuertesporentidad`  AS SELECT `partidas`.`CausaMuerte` AS `Entidad`, count(0) AS `Muertes` FROM `partidas` WHERE `partidas`.`CausaMuerte` <> 'Ninguna' GROUP BY `partidas`.`CausaMuerte` ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `compras`
--
ALTER TABLE `compras`
  ADD PRIMARY KEY (`ID_Compra`),
  ADD KEY `Partida` (`Partida`),
  ADD KEY `Item` (`Item`);

--
-- Indices de la tabla `encuentros`
--
ALTER TABLE `encuentros`
  ADD PRIMARY KEY (`ID_Encuentro`),
  ADD KEY `Partida` (`Partida`),
  ADD KEY `Entidad` (`Entidad`),
  ADD KEY `Resultado` (`Resultado`);

--
-- Indices de la tabla `entidades`
--
ALTER TABLE `entidades`
  ADD PRIMARY KEY (`Nombre`);

--
-- Indices de la tabla `hallazgos`
--
ALTER TABLE `hallazgos`
  ADD PRIMARY KEY (`ID_Hallazgo`),
  ADD KEY `Partida` (`Partida`),
  ADD KEY `Item` (`Item`);

--
-- Indices de la tabla `items`
--
ALTER TABLE `items`
  ADD PRIMARY KEY (`Nombre`);

--
-- Indices de la tabla `partidas`
--
ALTER TABLE `partidas`
  ADD PRIMARY KEY (`Codigo_Partida`),
  ADD KEY `CausaMuerte` (`CausaMuerte`);

--
-- Indices de la tabla `resultados`
--
ALTER TABLE `resultados`
  ADD PRIMARY KEY (`Nombre`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `compras`
--
ALTER TABLE `compras`
  MODIFY `ID_Compra` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `encuentros`
--
ALTER TABLE `encuentros`
  MODIFY `ID_Encuentro` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `hallazgos`
--
ALTER TABLE `hallazgos`
  MODIFY `ID_Hallazgo` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `partidas`
--
ALTER TABLE `partidas`
  MODIFY `Codigo_Partida` int(11) NOT NULL AUTO_INCREMENT;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `compras`
--
ALTER TABLE `compras`
  ADD CONSTRAINT `compras_ibfk_1` FOREIGN KEY (`Partida`) REFERENCES `partidas` (`Codigo_Partida`),
  ADD CONSTRAINT `compras_ibfk_2` FOREIGN KEY (`Item`) REFERENCES `items` (`Nombre`);

--
-- Filtros para la tabla `encuentros`
--
ALTER TABLE `encuentros`
  ADD CONSTRAINT `encuentros_ibfk_1` FOREIGN KEY (`Partida`) REFERENCES `partidas` (`Codigo_Partida`),
  ADD CONSTRAINT `encuentros_ibfk_2` FOREIGN KEY (`Entidad`) REFERENCES `entidades` (`Nombre`),
  ADD CONSTRAINT `encuentros_ibfk_3` FOREIGN KEY (`Resultado`) REFERENCES `resultados` (`Nombre`);

--
-- Filtros para la tabla `hallazgos`
--
ALTER TABLE `hallazgos`
  ADD CONSTRAINT `hallazgos_ibfk_1` FOREIGN KEY (`Partida`) REFERENCES `partidas` (`Codigo_Partida`),
  ADD CONSTRAINT `hallazgos_ibfk_2` FOREIGN KEY (`Item`) REFERENCES `items` (`Nombre`);

--
-- Filtros para la tabla `partidas`
--
ALTER TABLE `partidas`
  ADD CONSTRAINT `partidas_ibfk_1` FOREIGN KEY (`CausaMuerte`) REFERENCES `entidades` (`Nombre`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
