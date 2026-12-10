-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 06-11-2026 a las 01:20:26
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `bdd_veterinaria`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `admins`
--

CREATE TABLE `admins` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `admins`
--

INSERT INTO `admins` (`id`, `email`, `password_hash`, `created_at`) VALUES
(1, 'vetcare987@gmail.com', '$2y$10$DaSz3XZhevJlljEVuWyY/uunn14RVBtVIhV/8atNH0JvbdJXXdKGm', '2026-10-21 03:00:17');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `appointments`
--

CREATE TABLE `appointments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `clinic_id` bigint(20) UNSIGNED NOT NULL,
  `client_id` bigint(20) UNSIGNED NOT NULL,
  `pet_id` bigint(20) UNSIGNED NOT NULL,
  `vet_user_id` int(11) DEFAULT NULL,
  `requested_by` enum('cliente','veterinaria') NOT NULL,
  `appointment_at` datetime NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `status` enum('Solicitado','Confirmado','Cancelado','Atendido') NOT NULL DEFAULT 'Solicitado',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `appointments`
--

INSERT INTO `appointments` (`id`, `clinic_id`, `client_id`, `pet_id`, `vet_user_id`, `requested_by`, `appointment_at`, `reason`, `status`, `created_at`) VALUES
(1, 3, 2, 2, NULL, 'veterinaria', '2026-10-22 09:29:00', 'vacunacion', 'Atendido', '2026-10-21 12:29:18'),
(2, 3, 2, 2, 6, 'cliente', '2026-11-09 17:15:00', 'Control', 'Atendido', '2026-11-04 13:28:59'),
(6, 3, 2, 2, 6, 'veterinaria', '2026-11-09 17:00:00', 'Consulta general', 'Solicitado', '2026-11-04 14:54:14'),
(7, 3, 4, 5, 9, 'veterinaria', '2026-11-09 14:15:00', 'Análisis clínicos', 'Solicitado', '2026-11-05 18:36:16'),
(8, 3, 1, 1, 9, 'veterinaria', '2026-11-09 14:00:00', 'Control', 'Confirmado', '2026-11-05 18:37:12'),
(9, 3, 4, 2, NULL, 'veterinaria', '2026-11-05 15:45:00', 'Dermatología', 'Atendido', '2026-11-05 18:43:47'),
(10, 3, 2, 7, 3, 'veterinaria', '2026-11-05 16:00:00', 'Dermatología', 'Atendido', '2026-11-05 18:44:24'),
(11, 3, 4, 2, 9, 'veterinaria', '2026-11-05 16:15:00', 'Cirugía', 'Cancelado', '2026-11-05 18:44:53'),
(12, 3, 4, 2, 9, 'veterinaria', '2026-11-06 12:15:00', 'Desparasitación', 'Confirmado', '2026-11-05 18:46:40'),
(13, 3, 2, 2, 3, 'veterinaria', '2026-11-09 12:45:00', 'Consulta general', 'Confirmado', '2026-11-05 18:49:47'),
(14, 3, 2, 8, 3, 'veterinaria', '2026-11-06 12:30:00', 'Vacunación', 'Confirmado', '2026-11-05 20:28:26'),
(15, 3, 2, 2, 3, 'veterinaria', '2026-11-06 12:45:00', 'Control', 'Confirmado', '2026-11-05 20:47:17'),
(16, 3, 2, 2, 3, 'cliente', '2026-12-07 14:00:00', 'Odontología', 'Solicitado', '2026-11-05 20:58:04'),
(17, 1, 4, 2, 1, 'veterinaria', '2026-11-17 23:30:00', 'Desparasitación', 'Confirmado', '2026-11-05 23:47:05');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `audit_log`
--

CREATE TABLE `audit_log` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `clinic_id` bigint(20) UNSIGNED DEFAULT NULL,
  `vet_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `entity_type` varchar(60) NOT NULL,
  `entity_id` bigint(20) UNSIGNED NOT NULL,
  `action` varchar(60) NOT NULL,
  `details` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`details`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `audit_log`
--

INSERT INTO `audit_log` (`id`, `clinic_id`, `vet_user_id`, `entity_type`, `entity_id`, `action`, `details`, `created_at`) VALUES
(1, 1, 1, 'pet', 1, 'created', '{\"name\":\"tobi\",\"client_id\":1}', '2026-10-16 16:24:51'),
(2, 2, 2, 'pet', 2, 'created', '{\"name\":\"Apolo\",\"client_id\":2}', '2026-10-21 03:17:32'),
(3, 3, 3, 'consultation', 2, 'updated', '{\"before\":{\"reason\":\"Vacuna\",\"notes\":\"dolor fisico\",\"diagnosis\":\"dolor estomacal\",\"treatment\":\"Penisilina cada 3 dias\",\"status\":\"En proceso\"},\"after\":{\"reason\":\"Vacuna\",\"notes\":\"dolor fisico\",\"diagnosis\":\"dolor estomacal\",\"treatment\":\"Penisilina cada 3 dias\",\"status\":\"En proceso\"}}', '2026-10-21 12:33:42'),
(4, 3, 3, 'consultation', 2, 'updated', '{\"before\":{\"reason\":\"Vacuna\",\"notes\":\"dolor fisico\",\"diagnosis\":\"dolor estomacal\",\"treatment\":\"Penisilina cada 3 dias\",\"status\":\"En proceso\"},\"after\":{\"reason\":\"Vacuna\",\"notes\":\"dolor fisico\",\"diagnosis\":\"dolor estomacal\",\"treatment\":\"Penisilina cada 3 dias\",\"status\":\"Dado de Alta\"}}', '2026-10-21 13:01:13'),
(5, NULL, NULL, 'client', 4, 'admin_update', '{\"full_name\":\"Ricardo Rickenbacher\",\"dni\":\"474747\",\"email\":\"ricardorickenbacher@gmail.com\"}', '2026-10-28 05:21:25'),
(6, NULL, NULL, 'pet', 3, 'client_deleted', '{\"client_id\":2,\"reason\":\"Fallecimiento\"}', '2026-11-01 21:58:25'),
(7, 2, 2, 'consultation', 4, 'updated', '{\"before\":{\"reason\":\"Vacuna\",\"notes\":\"7\",\"diagnosis\":\"1\",\"treatment\":\"1\",\"status\":\"Dado de Alta\"},\"after\":{\"reason\":\"Vacuna\",\"notes\":\"Paciente acude para aplicación de refuerzo anual de vacuna séxtuple. Se realiza examen clínico general previo: temperatura normal (38.5 °C), mucosas rosadas, hidratación adecuada, ganglios linfáticos sin alteraciones y auscultación cardiopulmonar sin ruidos agregados. Se administra la vacuna por vía subcutánea sin reacciones adversas inmediatas. Se aconseja reposo relativo durante las próximas 24 horas.\",\"diagnosis\":\"Paciente clínico sano apto para inmunización profiláctica anual.\",\"treatment\":\"Aplicación de vacuna séxtuple anual (realizada en consultorio).\\r\\n\\r\\nControl periódico y observación en domicilio por posible somnolencia leve post-vacunación.\",\"status\":\"Dado de Alta\"}}', '2026-11-03 18:28:38'),
(8, 3, 3, 'consultation', 3, 'updated', '{\"before\":{\"reason\":\"Vacuna\",\"notes\":\"dfdf\",\"diagnosis\":\"sdfsdfsd\",\"treatment\":\"sdfsdfsdf\",\"status\":\"En proceso\"},\"after\":{\"reason\":\"Control\",\"notes\":\"Control de rutina periódico. Apolo se presenta activo, alerta y con excelente condición corporal (peso estable de 14.2 kg). Se revisan cavidad oral (leve placa de sarro incipiente), estado de pelaje y piel (sin ectoparásitos ni lesiones). Se procede a corte de uñas y limpieza superficial de conductos auditivos.\",\"diagnosis\":\"Paciente en buen estado general de salud \\/ Control periódico de rutina sin hallazgos patológicos de relevancia.\",\"treatment\":\"Mantenimiento de dieta equilibrada habitual.\\r\\n\\r\\nPlan de higiene dental preventiva en casa (cepillado periódico con pasta apta para canes).\\r\\n\\r\\nPróximo control general sugerido en 6 meses.\",\"status\":\"En proceso\"}}', '2026-11-03 18:46:56'),
(9, 3, 3, 'consultation', 2, 'updated', '{\"before\":{\"reason\":\"Vacuna\",\"notes\":\"dolor fisico\",\"diagnosis\":\"dolor estomacal\",\"treatment\":\"Penisilina cada 3 dias\",\"status\":\"Dado de Alta\"},\"after\":{\"reason\":\"Desparasitación\",\"notes\":\"Consulta programada para plan trimestral de desparasitación interna y externa. Tutor refiere buen apetito, correcta hidratación y deposiciones normales. Al examen físico, abdomen blando, depresible y indoloro a la palpación. Sin signos de parásitos en materia fecal reciente.\",\"diagnosis\":\"Protocolo preventivo de desparasitación al día \\/ Sin alteraciones digestivas aparentes.\",\"treatment\":\"Administración oral de comprimido antiparasitario interno de amplio espectro (Praziquantel \\/ Pirantel \\/ Febantel) según franja de peso correspondiente.\\r\\n\\r\\nRefuerzo de pipeta tópica externa para control de pulgas y garrapatas.\\r\\n\\r\\nRepetir esquema trimestralmente según fecha sugerida.\",\"status\":\"Dado de Alta\"}}', '2026-11-03 18:51:34'),
(10, 3, 3, 'consultation', 3, 'updated', '{\"before\":{\"reason\":\"Control\",\"notes\":\"Control de rutina periódico. Apolo se presenta activo, alerta y con excelente condición corporal (peso estable de 14.2 kg). Se revisan cavidad oral (leve placa de sarro incipiente), estado de pelaje y piel (sin ectoparásitos ni lesiones). Se procede a corte de uñas y limpieza superficial de conductos auditivos.\",\"diagnosis\":\"Paciente en buen estado general de salud \\/ Control periódico de rutina sin hallazgos patológicos de relevancia.\",\"treatment\":\"Mantenimiento de dieta equilibrada habitual.\\r\\n\\r\\nPlan de higiene dental preventiva en casa (cepillado periódico con pasta apta para canes).\\r\\n\\r\\nPróximo control general sugerido en 6 meses.\",\"status\":\"En proceso\",\"medication\":\"penisilina\",\"medication_id\":1,\"purchase_needed\":0},\"after\":{\"reason\":\"Control\",\"notes\":\"Control de rutina periódico. Apolo se presenta activo, alerta y con excelente condición corporal (peso estable de 14.2 kg). Se revisan cavidad oral (leve placa de sarro incipiente), estado de pelaje y piel (sin ectoparásitos ni lesiones). Se procede a corte de uñas y limpieza superficial de conductos auditivos.\",\"diagnosis\":\"Paciente en buen estado general de salud \\/ Control periódico de rutina sin hallazgos patológicos de relevancia.\",\"treatment\":\"Mantenimiento de dieta equilibrada habitual.\\r\\n\\r\\nPlan de higiene dental preventiva en casa (cepillado periódico con pasta apta para canes).\\r\\n\\r\\nPróximo control general sugerido en 6 meses.\",\"status\":\"En proceso\",\"medication\":null,\"medication_id\":null,\"purchase_needed\":0}}', '2026-11-03 18:58:18'),
(11, 3, 3, 'consultation', 2, 'updated', '{\"before\":{\"reason\":\"Desparasitación\",\"notes\":\"Consulta programada para plan trimestral de desparasitación interna y externa. Tutor refiere buen apetito, correcta hidratación y deposiciones normales. Al examen físico, abdomen blando, depresible y indoloro a la palpación. Sin signos de parásitos en materia fecal reciente.\",\"diagnosis\":\"Protocolo preventivo de desparasitación al día \\/ Sin alteraciones digestivas aparentes.\",\"treatment\":\"Administración oral de comprimido antiparasitario interno de amplio espectro (Praziquantel \\/ Pirantel \\/ Febantel) según franja de peso correspondiente.\\r\\n\\r\\nRefuerzo de pipeta tópica externa para control de pulgas y garrapatas.\\r\\n\\r\\nRepetir esquema trimestralmente según fecha sugerida.\",\"status\":\"Dado de Alta\",\"medication\":\"penisilina\",\"medication_id\":1,\"purchase_needed\":0},\"after\":{\"reason\":\"Desparasitación\",\"notes\":\"Consulta programada para plan trimestral de desparasitación interna y externa. Tutor refiere buen apetito, correcta hidratación y deposiciones normales. Al examen físico, abdomen blando, depresible y indoloro a la palpación. Sin signos de parásitos en materia fecal reciente.\",\"diagnosis\":\"Protocolo preventivo de desparasitación al día \\/ Sin alteraciones digestivas aparentes.\",\"treatment\":\"Administración oral de comprimido antiparasitario interno de amplio espectro (Praziquantel \\/ Pirantel \\/ Febantel) según franja de peso correspondiente.\\r\\n\\r\\nRefuerzo de pipeta tópica externa para control de pulgas y garrapatas.\\r\\n\\r\\nRepetir esquema trimestralmente según fecha sugerida.\",\"status\":\"Dado de Alta\",\"medication\":null,\"medication_id\":null,\"purchase_needed\":0}}', '2026-11-03 18:58:44'),
(12, 3, 3, 'medication', 1, 'deleted', '{\"name\":\"penisilina\",\"quantity_at_deletion\":3,\"consultations_preserved\":0}', '2026-11-03 19:12:45'),
(13, 3, 3, 'medication', 4, 'created', '{\"name\":\"Meloxicam\",\"initial_quantity\":10}', '2026-11-03 19:14:43'),
(14, 3, 3, 'medication', 5, 'created', '{\"name\":\"Amoxicilina + Ácido Clavulánico\",\"initial_quantity\":20}', '2026-11-03 19:15:17'),
(15, 3, 3, 'medication', 6, 'created', '{\"name\":\"Carprofeno\",\"initial_quantity\":15}', '2026-11-03 19:15:37'),
(16, 3, 3, 'medication', 7, 'created', '{\"name\":\"Prednisona \\/ Prednisolona\",\"initial_quantity\":15}', '2026-11-03 19:15:57'),
(17, 3, 3, 'medication', 8, 'created', '{\"name\":\"Afoxolaner \\/ Fluralaner\",\"initial_quantity\":0}', '2026-11-03 19:16:43'),
(18, 3, 3, 'consultation', 3, 'updated', '{\"before\":{\"reason\":\"Control\",\"notes\":\"Control de rutina periódico. Apolo se presenta activo, alerta y con excelente condición corporal (peso estable de 14.2 kg). Se revisan cavidad oral (leve placa de sarro incipiente), estado de pelaje y piel (sin ectoparásitos ni lesiones). Se procede a corte de uñas y limpieza superficial de conductos auditivos.\",\"diagnosis\":\"Paciente en buen estado general de salud \\/ Control periódico de rutina sin hallazgos patológicos de relevancia.\",\"treatment\":\"Mantenimiento de dieta equilibrada habitual.\\r\\n\\r\\nPlan de higiene dental preventiva en casa (cepillado periódico con pasta apta para canes).\\r\\n\\r\\nPróximo control general sugerido en 6 meses.\",\"status\":\"En proceso\",\"medication\":null,\"medication_id\":null,\"purchase_needed\":0},\"after\":{\"reason\":\"Control\",\"notes\":\"Control de rutina periódico. Apolo se presenta activo, alerta y con excelente condición corporal (peso estable de 14.2 kg). Se revisan cavidad oral (leve placa de sarro incipiente), estado de pelaje y piel (sin ectoparásitos ni lesiones). Se procede a corte de uñas y limpieza superficial de conductos auditivos.\",\"diagnosis\":\"Paciente en buen estado general de salud \\/ Control periódico de rutina sin hallazgos patológicos de relevancia.\",\"treatment\":\"Mantenimiento de dieta equilibrada habitual.\\r\\n\\r\\nPlan de higiene dental preventiva en casa (cepillado periódico con pasta apta para canes).\\r\\n\\r\\nPróximo control general sugerido en 6 meses.\",\"status\":\"En proceso\",\"medication\":\"Amoxicilina + Ácido Clavulánico\",\"medication_id\":5,\"purchase_needed\":0}}', '2026-11-03 19:32:14'),
(19, 3, 3, 'consultation', 2, 'updated', '{\"before\":{\"reason\":\"Desparasitación\",\"notes\":\"Consulta programada para plan trimestral de desparasitación interna y externa. Tutor refiere buen apetito, correcta hidratación y deposiciones normales. Al examen físico, abdomen blando, depresible y indoloro a la palpación. Sin signos de parásitos en materia fecal reciente.\",\"diagnosis\":\"Protocolo preventivo de desparasitación al día \\/ Sin alteraciones digestivas aparentes.\",\"treatment\":\"Administración oral de comprimido antiparasitario interno de amplio espectro (Praziquantel \\/ Pirantel \\/ Febantel) según franja de peso correspondiente.\\r\\n\\r\\nRefuerzo de pipeta tópica externa para control de pulgas y garrapatas.\\r\\n\\r\\nRepetir esquema trimestralmente según fecha sugerida.\",\"status\":\"Dado de Alta\",\"medication\":null,\"medication_id\":null,\"purchase_needed\":0},\"after\":{\"reason\":\"Desparasitación\",\"notes\":\"Consulta programada para plan trimestral de desparasitación interna y externa. Tutor refiere buen apetito, correcta hidratación y deposiciones normales. Al examen físico, abdomen blando, depresible y indoloro a la palpación. Sin signos de parásitos en materia fecal reciente.\",\"diagnosis\":\"Protocolo preventivo de desparasitación al día \\/ Sin alteraciones digestivas aparentes.\",\"treatment\":\"Administración oral de comprimido antiparasitario interno de amplio espectro (Praziquantel \\/ Pirantel \\/ Febantel) según franja de peso correspondiente.\\r\\n\\r\\nRefuerzo de pipeta tópica externa para control de pulgas y garrapatas.\\r\\n\\r\\nRepetir esquema trimestralmente según fecha sugerida.\",\"status\":\"Dado de Alta\",\"medication\":null,\"medication_id\":null,\"purchase_needed\":0}}', '2026-11-03 19:33:22'),
(20, 3, 3, 'consultation', 2, 'updated', '{\"before\":{\"reason\":\"Desparasitación\",\"notes\":\"Consulta programada para plan trimestral de desparasitación interna y externa. Tutor refiere buen apetito, correcta hidratación y deposiciones normales. Al examen físico, abdomen blando, depresible y indoloro a la palpación. Sin signos de parásitos en materia fecal reciente.\",\"diagnosis\":\"Protocolo preventivo de desparasitación al día \\/ Sin alteraciones digestivas aparentes.\",\"treatment\":\"Administración oral de comprimido antiparasitario interno de amplio espectro (Praziquantel \\/ Pirantel \\/ Febantel) según franja de peso correspondiente.\\r\\n\\r\\nRefuerzo de pipeta tópica externa para control de pulgas y garrapatas.\\r\\n\\r\\nRepetir esquema trimestralmente según fecha sugerida.\",\"status\":\"Dado de Alta\",\"medication\":null,\"medication_id\":null,\"purchase_needed\":0},\"after\":{\"reason\":\"Desparasitación\",\"notes\":\"Consulta programada para plan trimestral de desparasitación interna y externa. Tutor refiere buen apetito, correcta hidratación y deposiciones normales. Al examen físico, abdomen blando, depresible y indoloro a la palpación. Sin signos de parásitos en materia fecal reciente.\",\"diagnosis\":\"Protocolo preventivo de desparasitación al día \\/ Sin alteraciones digestivas aparentes.\",\"treatment\":\"Administración oral de comprimido antiparasitario interno de amplio espectro (Praziquantel \\/ Pirantel \\/ Febantel) según franja de peso correspondiente.\\r\\n\\r\\nRefuerzo de pipeta tópica externa para control de pulgas y garrapatas.\\r\\n\\r\\nRepetir esquema trimestralmente según fecha sugerida.\",\"status\":\"Dado de Alta\",\"medication\":\"Carprofeno\",\"medication_id\":6,\"purchase_needed\":0}}', '2026-11-03 19:33:49'),
(21, 3, 3, 'medication', 8, 'details_updated', '{\"name\":\"Afoxolaner \\/ Fluralaner\",\"brand\":\"\",\"purpose\":\"\"}', '2026-11-03 19:37:30'),
(22, 3, 3, 'medication', 5, 'details_updated', '{\"name\":\"Amoxicilina + Ácido Clavulánico\",\"brand\":\"Synulox\",\"purpose\":\"Antibiótico de amplio espectro.\"}', '2026-11-03 19:38:00'),
(23, 3, 3, 'medication', 6, 'details_updated', '{\"name\":\"Carprofeno\",\"brand\":\"\",\"purpose\":\"\"}', '2026-11-03 19:38:24'),
(24, 3, 3, 'medication', 8, 'details_updated', '{\"name\":\"Afoxolaner \\/ Fluralaner\",\"brand\":\"NexGard\",\"purpose\":\"Antiparasitario oral\"}', '2026-11-03 19:38:40'),
(25, 3, 3, 'medication', 6, 'details_updated', '{\"name\":\"Carprofeno\",\"brand\":\"Rimadyl\",\"purpose\":\"Antiinflamatorio no esteroideo (AINE) analgésico.\"}', '2026-11-03 19:39:19'),
(26, 3, 3, 'medication', 4, 'details_updated', '{\"name\":\"Meloxicam\",\"brand\":\"Metacam\",\"purpose\":\"Antiinflamatorio no esteroideo (AINE).\"}', '2026-11-03 19:39:45'),
(27, 3, 3, 'medication', 7, 'details_updated', '{\"name\":\"Prednisona \\/ Prednisolona\",\"brand\":\"Deltasona\",\"purpose\":\"Corticosteroide \\/ Antiinflamatorio e inmunosupresor.\"}', '2026-11-03 19:40:16'),
(28, 2, 2, 'medication', 9, 'created', '{\"name\":\"Oclacitinib\",\"initial_quantity\":10}', '2026-11-03 19:48:01'),
(29, 2, 2, 'medication', 10, 'created', '{\"name\":\"Cefalexina\",\"initial_quantity\":2}', '2026-11-03 19:48:26'),
(30, 2, 2, 'medication', 11, 'created', '{\"name\":\"Metronidazol\",\"initial_quantity\":4}', '2026-11-03 19:48:49'),
(31, 2, 2, 'consultation', 4, 'updated', '{\"before\":{\"reason\":\"Vacuna\",\"notes\":\"Paciente acude para aplicación de refuerzo anual de vacuna séxtuple. Se realiza examen clínico general previo: temperatura normal (38.5 °C), mucosas rosadas, hidratación adecuada, ganglios linfáticos sin alteraciones y auscultación cardiopulmonar sin ruidos agregados. Se administra la vacuna por vía subcutánea sin reacciones adversas inmediatas. Se aconseja reposo relativo durante las próximas 24 horas.\",\"diagnosis\":\"Paciente clínico sano apto para inmunización profiláctica anual.\",\"treatment\":\"Aplicación de vacuna séxtuple anual (realizada en consultorio).\\r\\n\\r\\nControl periódico y observación en domicilio por posible somnolencia leve post-vacunación.\",\"status\":\"Dado de Alta\",\"medication\":\"45\",\"medication_id\":null,\"purchase_needed\":1},\"after\":{\"reason\":\"Vacuna\",\"notes\":\"Paciente acude para aplicación de refuerzo anual de vacuna séxtuple. Se realiza examen clínico general previo: temperatura normal (38.5 °C), mucosas rosadas, hidratación adecuada, ganglios linfáticos sin alteraciones y auscultación cardiopulmonar sin ruidos agregados. Se administra la vacuna por vía subcutánea sin reacciones adversas inmediatas. Se aconseja reposo relativo durante las próximas 24 horas.\",\"diagnosis\":\"Paciente clínico sano apto para inmunización profiláctica anual.\",\"treatment\":\"Aplicación de vacuna séxtuple anual (realizada en consultorio).\\r\\n\\r\\nControl periódico y observación en domicilio por posible somnolencia leve post-vacunación.\",\"status\":\"Dado de Alta\",\"medication\":\"Metoclopramida (comprar en farmacia)\",\"medication_id\":null,\"purchase_needed\":1}}', '2026-11-03 19:49:33'),
(32, 2, 2, 'medication', 9, 'details_updated', '{\"name\":\"Oclacitinib\",\"brand\":\"Apoquel\",\"purpose\":\"Inhibidor selectivo de la Janus quinasa (JAK).\"}', '2026-11-03 19:56:34'),
(33, 2, 2, 'medication', 11, 'details_updated', '{\"name\":\"Metronidazol\",\"brand\":\"Flagyl\",\"purpose\":\"Antibiótico y antiparasitario (nitroimidazol).\"}', '2026-11-03 19:57:00'),
(34, 2, 2, 'medication', 10, 'details_updated', '{\"name\":\"Cefalexina\",\"brand\":\"Cephatabs\",\"purpose\":\"Antibiótico cefalosporínico de primera generación.\"}', '2026-11-03 19:57:20'),
(35, 2, 2, 'consultation', 4, 'updated', '{\"before\":{\"reason\":\"Vacuna\",\"notes\":\"Paciente acude para aplicación de refuerzo anual de vacuna séxtuple. Se realiza examen clínico general previo: temperatura normal (38.5 °C), mucosas rosadas, hidratación adecuada, ganglios linfáticos sin alteraciones y auscultación cardiopulmonar sin ruidos agregados. Se administra la vacuna por vía subcutánea sin reacciones adversas inmediatas. Se aconseja reposo relativo durante las próximas 24 horas.\",\"diagnosis\":\"Paciente clínico sano apto para inmunización profiláctica anual.\",\"treatment\":\"Aplicación de vacuna séxtuple anual (realizada en consultorio).\\r\\n\\r\\nControl periódico y observación en domicilio por posible somnolencia leve post-vacunación.\",\"status\":\"Dado de Alta\",\"medication\":\"Metoclopramida\",\"medication_id\":null,\"purchase_needed\":1},\"after\":{\"reason\":\"Vacuna\",\"notes\":\"Paciente acude para aplicación de refuerzo anual de vacuna séxtuple. Se realiza examen clínico general previo: temperatura normal (38.5 °C), mucosas rosadas, hidratación adecuada, ganglios linfáticos sin alteraciones y auscultación cardiopulmonar sin ruidos agregados. Se administra la vacuna por vía subcutánea sin reacciones adversas inmediatas. Se aconseja reposo relativo durante las próximas 24 horas.\",\"diagnosis\":\"Paciente clínico sano apto para inmunización profiláctica anual.\",\"treatment\":\"Aplicación de vacuna séxtuple anual (realizada en consultorio).\\r\\n\\r\\nControl periódico y observación en domicilio por posible somnolencia leve post-vacunación.\",\"status\":\"Dado de Alta\",\"medication\":\"Cefalexina\",\"medication_id\":10,\"purchase_needed\":0}}', '2026-11-03 19:58:12'),
(36, NULL, NULL, 'client', 9, 'admin_update', '{\"full_name\":\"Thiago Mantoani\",\"dni\":\"45219568\",\"email\":\"thiagomantoani0122@gmail.com\"}', '2026-11-03 20:02:21'),
(37, NULL, NULL, 'client', 5, 'admin_update', '{\"full_name\":\"Pedro Smith\",\"dni\":\"484848\",\"email\":\"pedro@gmail.com\"}', '2026-11-03 20:02:57'),
(38, NULL, NULL, 'client', 9, 'admin_update', '{\"full_name\":\"Thiago Mantoani\",\"dni\":\"494949\",\"email\":\"thiagomantoani0122@gmail.com\"}', '2026-11-03 20:03:08'),
(39, NULL, NULL, 'client', 2, 'admin_update', '{\"full_name\":\"Ivan Bruno\",\"dni\":\"464646\",\"email\":\"ivanignaciobruno@gmail.com\"}', '2026-11-03 20:07:28'),
(40, NULL, NULL, 'client', 4, 'admin_update', '{\"full_name\":\"Ricardo Rickenbacher\",\"dni\":\"474747\",\"email\":\"ricardorickenbacher@gmail.com\"}', '2026-11-03 20:07:40'),
(41, NULL, NULL, 'client', 5, 'admin_update', '{\"full_name\":\"Pedro Smith\",\"dni\":\"484848\",\"email\":\"pedro@gmail.com\"}', '2026-11-03 20:07:49'),
(42, NULL, NULL, 'client', 9, 'admin_update', '{\"full_name\":\"Thiago Mantoani\",\"dni\":\"494949\",\"email\":\"thiagomantoani0122@gmail.com\"}', '2026-11-03 20:07:57'),
(43, NULL, NULL, 'client', 1, 'admin_update', '{\"full_name\":\"Ivana Di Bruneli\",\"dni\":\"505050\",\"email\":\"ivanabruneli@gmail.com\"}', '2026-11-03 20:17:10'),
(44, NULL, NULL, 'client', 1, 'admin_update', '{\"full_name\":\"Ivana Di Bruneli\",\"dni\":\"505050\",\"email\":\"ivanabruneli@gmail.com\"}', '2026-11-03 20:17:18'),
(45, NULL, NULL, 'client', 4, 'admin_update', '{\"full_name\":\"Ricardo Rickenbacher\",\"dni\":\"474747\",\"email\":\"ricardorickenbacher@gmail.com\"}', '2026-11-03 20:19:58'),
(46, 3, 3, 'pet', 10, 'created', '{\"name\":\"Eustaquio\",\"client_id\":2}', '2026-11-04 13:04:59'),
(47, NULL, NULL, 'pet', 9, 'client_deleted', '{\"client_id\":2,\"reason\":\"Fallecimiento\"}', '2026-11-04 13:58:28'),
(48, NULL, NULL, 'pet', 10, 'client_deleted', '{\"client_id\":2,\"reason\":\"Fallecimiento\"}', '2026-11-04 13:58:53'),
(49, NULL, NULL, 'pet', 11, 'client_deleted', '{\"client_id\":2,\"reason\":\"Fallecimiento\"}', '2026-11-04 14:59:06'),
(50, 3, 3, 'medication', 5, 'stock_reduced', '{\"name\":\"Amoxicilina + Ácido Clavulánico\",\"previous_quantity\":19,\"subtracted_quantity\":10,\"new_quantity\":9}', '2026-11-05 16:15:44'),
(51, 3, 3, 'medication', 6, 'stock_reduced', '{\"name\":\"Carprofeno\",\"previous_quantity\":14,\"subtracted_quantity\":3,\"new_quantity\":11}', '2026-11-05 16:16:11'),
(52, 3, 3, 'medication', 6, 'stock_reduced', '{\"name\":\"Carprofeno\",\"previous_quantity\":11,\"subtracted_quantity\":7,\"new_quantity\":4}', '2026-11-05 16:16:20'),
(53, 3, 3, 'medication', 6, 'stock_reduced', '{\"name\":\"Carprofeno\",\"previous_quantity\":4,\"subtracted_quantity\":1,\"new_quantity\":3}', '2026-11-05 16:16:39'),
(54, 3, 3, 'medication', 12, 'created', '{\"name\":\"paracetamol\",\"initial_quantity\":6}', '2026-11-05 20:50:52'),
(55, 3, 3, 'medication', 12, 'restocked', '{\"name\":\"paracetamol\",\"previous_quantity\":6,\"added_quantity\":4,\"new_quantity\":10}', '2026-11-05 20:51:00'),
(56, 3, 3, 'medication', 12, 'stock_reduced', '{\"name\":\"paracetamol\",\"previous_quantity\":10,\"subtracted_quantity\":8,\"new_quantity\":2}', '2026-11-05 20:51:23'),
(57, 3, 3, 'medication', 12, 'deleted', '{\"name\":\"paracetamol\",\"quantity_at_deletion\":2,\"consultations_preserved\":0}', '2026-11-05 20:51:47'),
(58, 1, 1, 'medication', 13, 'created', '{\"name\":\"paracetamol\",\"initial_quantity\":10}', '2026-11-05 23:45:47'),
(59, 1, 1, 'medication', 14, 'created', '{\"name\":\"Antirrabica\",\"initial_quantity\":25}', '2026-11-05 23:45:55'),
(60, NULL, NULL, 'client', 10, 'admin_update', '{\"full_name\":\"Mariano Ingerto\",\"dni\":\"424242\",\"email\":\"mariano@gmail.com\"}', '2026-11-06 00:18:35'),
(61, NULL, NULL, 'plan_request', 1, 'payment_marked_manually', '{\"note\":\"\"}', '2026-11-06 00:19:42');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clients`
--

CREATE TABLE `clients` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `dni` varchar(30) NOT NULL,
  `nombre` varchar(100) DEFAULT '',
  `apellido` varchar(100) DEFAULT '',
  `full_name` varchar(180) NOT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `email` varchar(190) NOT NULL,
  `phone` varchar(50) NOT NULL,
  `avatar_path` varchar(255) DEFAULT NULL,
  `password_hash` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `clients`
--

INSERT INTO `clients` (`id`, `dni`, `nombre`, `apellido`, `full_name`, `first_name`, `last_name`, `email`, `phone`, `avatar_path`, `password_hash`, `created_at`, `updated_at`) VALUES
(1, '505050', 'Ivana', 'Di Bruneli', 'Ivana Di Bruneli', 'Ivana', 'Di Bruneli', 'ivanabruneli@gmail.com', '11 4455-6677', 'avatars/client_1_1fbe135366470f6c.webp', '$2y$10$KcYtasVwTkprRYszfFFUlOwMfWDFtzKjc173byTM.W/gwKZ6mAc7i', '2026-10-16 16:24:10', '2026-11-05 04:46:37'),
(2, '464646', 'Ivan', 'Bruno', 'Ivan Bruno', 'Ivan', 'Bruno', 'ivanignaciobruno@gmail.com', '11 4455-6666', 'avatars/client_2_e9c5092f983aad3f.webp', '$2y$10$1Y03rzBQIPTOHHYFBwzcQ.YmPMzvpYzp4OH9cAxbDcI8S68aB0T3y', '2026-10-21 03:12:47', '2026-11-05 04:46:37'),
(4, '474747', 'Ricardo', 'Rickenbacher', 'Ricardo Rickenbacher', 'Ricardo', 'Rickenbacher', 'ricardorickenbacher@gmail.com', '11 4455-6688', 'avatars/client_4_ce0db24f9ed2cad7.webp', '$2y$10$1Y03rzBQIPTOHHYFBwzcQ.YmPMzvpYzp4OH9cAxbDcI8S68aB0T3y', '2026-10-21 03:16:58', '2026-11-05 04:46:37'),
(5, '484848', 'Pedro', 'Smith', 'Pedro Smith', 'Pedro', 'Smith', 'pedro@gmail.com', '11 4455-6699', 'avatars/client_5_8beb96feffc364c4.webp', '$2y$10$1Y03rzBQIPTOHHYFBwzcQ.YmPMzvpYzp4OH9cAxbDcI8S68aB0T3y', '2026-10-21 14:59:44', '2026-11-05 04:46:37'),
(10, '424242', 'Mariano', 'Ingerto', 'Mariano Ingerto', 'Mariano', 'Ingerto', 'mariano@gmail.com', '111111', NULL, '$2y$10$IvczqLQdRaoBe/e9jcfcTeGFLFvsERYvJk3rbmEK2SR8nOwyN60eq', '2026-11-04 14:53:37', '2026-11-06 00:18:35'),
(12, '123', 'Jaun', 'Perez', 'Jaun Perez', 'Jaun', 'Perez', 'jaun@gmail.com', '1111', NULL, '$2y$10$UXVWYRz4RlKL5YJRiG1SJew54AdtdbygYyaWemtnKxTpCucS21I8q', '2026-11-05 20:46:17', '2026-11-05 20:46:17');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clinics`
--

CREATE TABLE `clinics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(160) NOT NULL,
  `email` varchar(190) NOT NULL,
  `street` varchar(180) DEFAULT NULL,
  `city` varchar(120) DEFAULT NULL,
  `province` varchar(80) DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `cuit` varchar(20) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `opening_hours` varchar(255) DEFAULT NULL,
  `available_days` varchar(100) DEFAULT NULL,
  `opening_time` time DEFAULT NULL,
  `closing_time` time DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `clinics`
--

INSERT INTO `clinics` (`id`, `name`, `email`, `street`, `city`, `province`, `active`, `created_at`, `cuit`, `phone`, `opening_hours`, `available_days`, `opening_time`, `closing_time`) VALUES
(1, 'Mautorrales', 'mautorrales@gmail.com', 'Belgrano 3747', 'San Martín', 'Buenos Aires', 1, '2026-10-16 16:23:03', '2010010020', '11 4455-7777', NULL, '', NULL, NULL),
(2, 'Veterinaria Santa Teresita', 'vetsanter@gmail.com', 'Plaza Belgrano', 'La Plata', 'Buenos Aires', 1, '2026-10-21 03:06:45', '2030030020', '444444', NULL, 'Lunes a Viernes', '08:00:00', '22:00:00'),
(3, 'Veterinaria La Matanza', 'vetmatanza@gmail.com', 'Dr. Rodolfo Monte 848', 'Morón', 'Buenos Aires', 1, '2026-10-21 03:08:40', '2020020020', '11111', NULL, 'Lunes a Domingos', '09:15:00', '17:30:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clinic_clients`
--

CREATE TABLE `clinic_clients` (
  `clinic_id` bigint(20) UNSIGNED NOT NULL,
  `client_id` bigint(20) UNSIGNED NOT NULL,
  `first_seen_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `last_seen_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `clinic_clients`
--

INSERT INTO `clinic_clients` (`clinic_id`, `client_id`, `first_seen_at`, `last_seen_at`) VALUES
(1, 1, '2026-10-16 16:24:10', '2026-10-16 16:39:06'),
(1, 4, '2026-10-21 23:38:33', '2026-11-05 23:47:55'),
(2, 2, '2026-10-21 03:12:47', '2026-11-04 12:15:28'),
(2, 4, '2026-10-21 03:16:58', '2026-11-03 19:55:55'),
(3, 1, '2026-11-05 18:37:12', '2026-11-05 18:37:12'),
(3, 2, '2026-10-21 03:31:48', '2026-11-05 20:47:17'),
(3, 4, '2026-10-21 12:26:23', '2026-11-05 18:46:40'),
(3, 5, '2026-10-21 14:59:44', '2026-10-21 14:59:44'),
(3, 10, '2026-11-04 14:53:37', '2026-11-04 14:53:38'),
(3, 12, '2026-11-05 20:46:17', '2026-11-05 20:46:17');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `consultations`
--

CREATE TABLE `consultations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `pet_id` bigint(20) UNSIGNED NOT NULL,
  `clinic_id` bigint(20) UNSIGNED NOT NULL,
  `vet_user_id` bigint(20) UNSIGNED NOT NULL,
  `reason` varchar(100) NOT NULL,
  `notes` text NOT NULL,
  `diagnosis` text DEFAULT NULL,
  `treatment` text DEFAULT NULL,
  `status` enum('En proceso','Dado de Alta') NOT NULL DEFAULT 'En proceso',
  `vaccine_expiry` date DEFAULT NULL,
  `next_dose` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `consultations`
--

INSERT INTO `consultations` (`id`, `pet_id`, `clinic_id`, `vet_user_id`, `reason`, `notes`, `diagnosis`, `treatment`, `status`, `vaccine_expiry`, `next_dose`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 'Consulta general', 'diarrea', 'parasitos en el estomago', 'paracetamol cada 2 dias', 'En proceso', NULL, NULL, '2026-10-16 16:26:25', '2026-10-16 16:26:25'),
(2, 2, 3, 3, 'Desparasitación', 'Consulta programada para plan trimestral de desparasitación interna y externa. Tutor refiere buen apetito, correcta hidratación y deposiciones normales. Al examen físico, abdomen blando, depresible y indoloro a la palpación. Sin signos de parásitos en materia fecal reciente.', 'Protocolo preventivo de desparasitación al día / Sin alteraciones digestivas aparentes.', 'Administración oral de comprimido antiparasitario interno de amplio espectro (Praziquantel / Pirantel / Febantel) según franja de peso correspondiente.\r\n\r\nRefuerzo de pipeta tópica externa para control de pulgas y garrapatas.\r\n\r\nRepetir esquema trimestralmente según fecha sugerida.', 'Dado de Alta', NULL, NULL, '2026-10-21 12:33:13', '2026-11-03 18:51:34'),
(3, 2, 3, 3, 'Control', 'Control de rutina periódico. Apolo se presenta activo, alerta y con excelente condición corporal (peso estable de 14.2 kg). Se revisan cavidad oral (leve placa de sarro incipiente), estado de pelaje y piel (sin ectoparásitos ni lesiones). Se procede a corte de uñas y limpieza superficial de conductos auditivos.', 'Paciente en buen estado general de salud / Control periódico de rutina sin hallazgos patológicos de relevancia.', 'Mantenimiento de dieta equilibrada habitual.\r\n\r\nPlan de higiene dental preventiva en casa (cepillado periódico con pasta apta para canes).\r\n\r\nPróximo control general sugerido en 6 meses.', 'En proceso', NULL, NULL, '2026-10-21 14:58:28', '2026-11-03 18:46:56'),
(4, 2, 2, 2, 'Vacuna', 'Paciente acude para aplicación de refuerzo anual de vacuna séxtuple. Se realiza examen clínico general previo: temperatura normal (38.5 °C), mucosas rosadas, hidratación adecuada, ganglios linfáticos sin alteraciones y auscultación cardiopulmonar sin ruidos agregados. Se administra la vacuna por vía subcutánea sin reacciones adversas inmediatas. Se aconseja reposo relativo durante las próximas 24 horas.', 'Paciente clínico sano apto para inmunización profiláctica anual.', 'Aplicación de vacuna séxtuple anual (realizada en consultorio).\r\n\r\nControl periódico y observación en domicilio por posible somnolencia leve post-vacunación.', 'Dado de Alta', '2027-10-15', '2027-10-12', '2026-10-24 21:23:44', '2026-11-03 18:28:38'),
(5, 8, 3, 3, 'Dermatología', 'Texto de prueba', 'Texto de prueba', 'Texto de prueba', 'En proceso', NULL, NULL, '2026-11-05 18:53:30', '2026-11-05 18:53:30'),
(6, 2, 3, 3, 'Consulta general', 'asdasdd', 'asdasd', 'asdasd', 'En proceso', NULL, NULL, '2026-11-05 20:26:22', '2026-11-05 20:26:22'),
(7, 2, 3, 3, 'Vacuna', 'dsad', 'sddsd', 'dsd', 'En proceso', '2031-02-09', '2034-02-13', '2026-11-05 20:39:49', '2026-11-05 20:39:49'),
(8, 2, 3, 3, 'Vacuna', 'sdsd', 'sdsd', 'sdsd', 'En proceso', '2004-11-16', '2025-06-06', '2026-11-05 20:45:23', '2026-11-05 20:45:23');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `consultation_files`
--

CREATE TABLE `consultation_files` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `consultation_id` bigint(20) UNSIGNED NOT NULL,
  `uploaded_by` enum('cliente','veterinaria') NOT NULL,
  `uploader_id` bigint(20) UNSIGNED NOT NULL,
  `original_name` varchar(255) NOT NULL,
  `stored_name` varchar(255) NOT NULL,
  `mime_type` varchar(120) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `consultation_files`
--

INSERT INTO `consultation_files` (`id`, `consultation_id`, `uploaded_by`, `uploader_id`, `original_name`, `stored_name`, `mime_type`, `created_at`) VALUES
(2, 2, 'veterinaria', 3, 'informe_desparasitacion_apolo_2026-10-21.jpg', 'cf_2_89462eff3cb8c1f4.webp', 'image/webp', '2026-11-03 19:33:56'),
(3, 4, 'veterinaria', 2, 'informe_vacuna_apolo_2026-10-24.pdf', 'cf_4_a145735529dfbdac.pdf', 'application/pdf', '2026-11-03 19:45:40');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `consultation_medications`
--

CREATE TABLE `consultation_medications` (
  `consultation_id` bigint(20) UNSIGNED NOT NULL,
  `medication_id` bigint(20) UNSIGNED DEFAULT NULL,
  `other_medication` varchar(180) DEFAULT NULL,
  `purchase_needed` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `consultation_medications`
--

INSERT INTO `consultation_medications` (`consultation_id`, `medication_id`, `other_medication`, `purchase_needed`) VALUES
(1, NULL, 'paracetamol', 1),
(2, 6, NULL, 0),
(3, 5, NULL, 0),
(4, 10, NULL, 0),
(5, 7, NULL, 0),
(6, 6, NULL, 0),
(7, 5, NULL, 0),
(8, 5, NULL, 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `medications`
--

CREATE TABLE `medications` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `clinic_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(180) NOT NULL,
  `brand` varchar(180) DEFAULT NULL,
  `purpose` text DEFAULT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `last_restock_quantity` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `medications`
--

INSERT INTO `medications` (`id`, `clinic_id`, `name`, `brand`, `purpose`, `quantity`, `last_restock_quantity`, `created_at`, `updated_at`) VALUES
(4, 3, 'Meloxicam', 'Metacam', 'Antiinflamatorio no esteroideo (AINE).', 10, 10, '2026-11-03 19:39:45', '2026-11-03 19:39:45'),
(5, 3, 'Amoxicilina + Ácido Clavulánico', 'Synulox', 'Antibiótico de amplio espectro.', 7, 19, '2026-11-05 20:45:23', '2026-11-05 20:45:23'),
(6, 3, 'Carprofeno', 'Rimadyl', 'Antiinflamatorio no esteroideo (AINE) analgésico.', 2, 14, '2026-11-05 20:26:22', '2026-11-05 20:26:22'),
(7, 3, 'Prednisona / Prednisolona', 'Deltasona', 'Corticosteroide / Antiinflamatorio e inmunosupresor.', 14, 15, '2026-11-05 18:53:30', '2026-11-05 18:53:30'),
(8, 3, 'Afoxolaner / Fluralaner', 'NexGard', 'Antiparasitario oral', 0, 0, '2026-11-03 19:38:40', '2026-11-03 19:38:40'),
(9, 2, 'Oclacitinib', 'Apoquel', 'Inhibidor selectivo de la Janus quinasa (JAK).', 10, 10, '2026-11-03 19:56:34', '2026-11-03 19:56:34'),
(10, 2, 'Cefalexina', 'Cephatabs', 'Antibiótico cefalosporínico de primera generación.', 1, 2, '2026-11-03 19:58:12', '2026-11-03 19:58:12'),
(11, 2, 'Metronidazol', 'Flagyl', 'Antibiótico y antiparasitario (nitroimidazol).', 4, 4, '2026-11-03 19:57:00', '2026-11-03 19:57:00'),
(13, 1, 'paracetamol', NULL, NULL, 10, 10, '2026-11-05 23:45:47', '2026-11-05 23:45:47'),
(14, 1, 'Antirrabica', NULL, NULL, 25, 25, '2026-11-05 23:45:55', '2026-11-05 23:45:55');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pets`
--

CREATE TABLE `pets` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `client_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(120) NOT NULL,
  `animal_type` varchar(80) NOT NULL,
  `sexo` enum('Macho','Hembra') DEFAULT NULL,
  `breed` varchar(120) DEFAULT NULL,
  `weight_kg` decimal(7,2) DEFAULT NULL,
  `height_cm` decimal(7,2) DEFAULT NULL,
  `birth_date` date DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `pets`
--

INSERT INTO `pets` (`id`, `client_id`, `name`, `animal_type`, `sexo`, `breed`, `weight_kg`, `height_cm`, `birth_date`, `photo_path`, `created_at`) VALUES
(1, 1, 'Tobi', 'Perro', 'Macho', 'Beagle', 21.00, 41.50, '2021-03-10', 'pets/6adc029637b130ac1108774db758d34e12905ef6.webp', '2026-10-16 16:24:51'),
(2, 2, 'Apolo', 'Perro', 'Macho', 'Shitsu', 8.50, 0.20, '2013-10-11', 'pets/db283741f9eaac9df9cdf39aa99f81d7efc3d566.jpg', '2026-10-21 03:17:32'),
(5, 4, 'Eustaquio', 'Roedor', 'Macho', 'Chinchilla', 10.00, 10.00, '2008-06-17', 'pets/706a7c913a3fb5d656a3f73b2b97a0d099955963.webp', '2026-10-28 05:23:53'),
(7, 2, 'Teseo', 'Roedor', 'Macho', 'Chinchilla', 2.00, 12.00, NULL, NULL, '2026-11-03 16:15:36'),
(8, 2, 'Eustaquio', 'Ave', 'Macho', 'Guacamayo', 12.00, 15.00, NULL, NULL, '2026-11-03 16:16:09'),
(12, 2, 'Luna', 'Gato', 'Hembra', 'Tricolor', 12.00, 44.00, '2019-01-16', NULL, '2026-11-05 20:56:01');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pet_access_codes`
--

CREATE TABLE `pet_access_codes` (
  `id` int(11) NOT NULL,
  `pet_id` int(11) NOT NULL,
  `code` varchar(10) NOT NULL,
  `action_type` varchar(50) DEFAULT 'modify_history',
  `created_by_client_id` int(11) NOT NULL,
  `used_by_vet_user_id` int(11) DEFAULT NULL,
  `used_at` datetime DEFAULT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `pet_access_codes`
--

INSERT INTO `pet_access_codes` (`id`, `pet_id`, `code`, `action_type`, `created_by_client_id`, `used_by_vet_user_id`, `used_at`, `expires_at`, `created_at`) VALUES
(1, 2, '234943', 'modify_history', 2, NULL, NULL, '2026-10-24 23:51:04', '2026-10-24 21:21:04'),
(2, 2, '396125', 'modify_history', 2, NULL, NULL, '2026-10-24 23:51:06', '2026-10-24 21:21:06'),
(3, 2, '247998', 'modify_history', 2, NULL, NULL, '2026-10-24 23:51:06', '2026-10-24 21:21:06'),
(4, 2, '204350', 'modify_history', 2, NULL, NULL, '2026-10-24 23:51:06', '2026-10-24 21:21:06'),
(5, 2, '506225', 'modify_history', 2, NULL, NULL, '2026-10-24 23:51:06', '2026-10-24 21:21:06'),
(6, 2, '171325', 'modify_history', 2, NULL, NULL, '2026-10-24 23:51:06', '2026-10-24 21:21:06'),
(7, 2, '399164', 'modify_history', 2, NULL, NULL, '2026-10-24 23:51:07', '2026-10-24 21:21:07'),
(8, 2, '544696', 'modify_history', 2, NULL, NULL, '2026-10-24 23:51:07', '2026-10-24 21:21:07'),
(9, 2, '474794', 'modify_history', 2, 2, '2026-10-24 18:23:44', '2026-10-24 23:51:07', '2026-10-24 21:21:07'),
(10, 2, '613049', 'modify_history', 2, NULL, NULL, '2026-10-27 21:33:18', '2026-10-28 00:03:18'),
(11, 2, '904586', 'modify_history', 2, NULL, NULL, '2026-10-27 21:33:21', '2026-10-28 00:03:21'),
(12, 2, '332838', 'modify_history', 2, NULL, '2026-11-03 11:33:34', '2026-11-03 12:02:24', '2026-11-03 14:32:24'),
(13, 2, '662226', 'modify_history', 2, NULL, NULL, '2026-11-03 12:03:34', '2026-11-03 14:33:34'),
(14, 2, '901660', 'modify_history', 2, NULL, '2026-11-03 15:28:21', '2026-11-03 15:58:15', '2026-11-03 18:28:15'),
(15, 2, '365159', 'modify_history', 2, NULL, '2026-11-03 15:28:23', '2026-11-03 15:58:21', '2026-11-03 18:28:21'),
(16, 2, '675094', 'modify_history', 2, 2, '2026-11-03 15:28:38', '2026-11-03 15:58:23', '2026-11-03 18:28:23'),
(17, 2, '141039', 'modify_history', 2, 3, '2026-11-03 15:46:56', '2026-11-03 16:16:49', '2026-11-03 18:46:49'),
(18, 2, '862258', 'modify_history', 2, 3, '2026-11-03 15:51:34', '2026-11-03 16:21:25', '2026-11-03 18:51:25'),
(19, 2, '144937', 'modify_history', 2, 3, '2026-11-03 15:58:18', '2026-11-03 16:28:04', '2026-11-03 18:58:04'),
(20, 2, '221620', 'modify_history', 2, 3, '2026-11-03 15:58:44', '2026-11-03 16:28:37', '2026-11-03 18:58:37'),
(21, 2, '392414', 'modify_history', 2, 3, '2026-11-03 16:32:14', '2026-11-03 17:02:04', '2026-11-03 19:32:04'),
(22, 2, '578125', 'modify_history', 2, 3, '2026-11-03 16:33:21', '2026-11-03 17:03:15', '2026-11-03 19:33:15'),
(23, 2, '441087', 'modify_history', 2, 3, '2026-11-03 16:33:49', '2026-11-03 17:03:31', '2026-11-03 19:33:31'),
(24, 2, '441106', 'modify_history', 2, 2, '2026-11-03 16:49:33', '2026-11-03 17:19:27', '2026-11-03 19:49:27'),
(25, 2, '910240', 'modify_history', 2, 2, '2026-11-03 16:58:12', '2026-11-03 17:28:02', '2026-11-03 19:58:02'),
(26, 2, '995088', 'modify_history', 2, NULL, '2026-11-04 11:55:51', '2026-11-04 12:25:48', '2026-11-04 14:55:48'),
(27, 2, '847231', 'modify_history', 2, NULL, '2026-11-04 11:55:51', '2026-11-04 12:25:51', '2026-11-04 14:55:51'),
(28, 2, '895980', 'modify_history', 2, NULL, '2026-11-04 11:55:52', '2026-11-04 12:25:51', '2026-11-04 14:55:51'),
(29, 2, '147284', 'modify_history', 2, NULL, NULL, '2026-11-04 12:25:52', '2026-11-04 14:55:52'),
(30, 7, '879547', 'modify_history', 2, NULL, '2026-11-04 11:55:54', '2026-11-04 12:25:53', '2026-11-04 14:55:53'),
(31, 7, '257926', 'modify_history', 2, NULL, NULL, '2026-11-04 12:25:54', '2026-11-04 14:55:54'),
(32, 2, '663922', 'modify_history', 2, NULL, NULL, '2026-11-05 16:22:34', '2026-11-05 18:52:34'),
(33, 8, '212036', 'modify_history', 2, 3, '2026-11-05 15:53:30', '2026-11-05 16:22:50', '2026-11-05 18:52:50'),
(34, 2, '728941', 'modify_history', 2, 3, '2026-11-05 17:26:22', '2026-11-05 17:54:42', '2026-11-05 20:24:42'),
(35, 2, '813067', 'modify_history', 2, 3, '2026-11-05 17:39:49', '2026-11-05 18:09:11', '2026-11-05 20:39:11'),
(36, 2, '501972', 'modify_history', 2, 3, '2026-11-05 17:45:23', '2026-11-05 18:15:03', '2026-11-05 20:45:03'),
(37, 2, '289803', 'modify_history', 2, NULL, NULL, '2026-11-05 18:26:19', '2026-11-05 20:56:19');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pet_co_owners`
--

CREATE TABLE `pet_co_owners` (
  `id` int(11) NOT NULL,
  `pet_id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `pet_co_owners`
--

INSERT INTO `pet_co_owners` (`id`, `pet_id`, `client_id`, `created_at`) VALUES
(1, 2, 4, '2026-10-24 22:34:27');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `remember_tokens`
--

CREATE TABLE `remember_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_type` enum('vet','client','admin') NOT NULL DEFAULT 'vet',
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `vet_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `selector` char(24) NOT NULL,
  `validator_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `remember_tokens`
--

INSERT INTO `remember_tokens` (`id`, `user_type`, `user_id`, `vet_user_id`, `selector`, `validator_hash`, `expires_at`, `created_at`) VALUES
(1, 'vet', 0, 0, '57d6ecd2294ae58f7c2f0ce8', '64cd6edd8ebe7b8768b8d0707ec5e140faeb620777053ed474300f9b9a8cf8ba', '2026-12-20 20:33:59', '2026-10-21 23:33:59'),
(41, 'client', 2, NULL, '13714c3dbf7a96414078005b', '05e4258a3e4ad0bd0c95b69ee179e471032e0b41e836c975a230d648d831fbbe', '2027-01-02 15:28:09', '2026-11-03 18:28:09'),
(43, 'client', 2, NULL, 'c8ed6c7dbba6b1fe73bbfe27', '7ec6f6745e782d7d46b52ab8121d45bc4637d258295d9bae8221b5befe069ee9', '2027-01-02 15:54:42', '2026-11-03 18:54:42'),
(98, 'vet', 3, 3, '34058316fc528abbe8b77406', 'c1e3efe0007ff948511da4fbb4067e1d5176eabcb469f963fddcbac79a8842ec', '2027-01-04 13:15:21', '2026-11-05 16:15:21'),
(104, 'client', 2, NULL, '96400d89b4fb832eae15bca4', '998936f3dd3f5279e9360b33dfbc9ecc50030d329a7218ab4453c45285113940', '2027-01-04 15:52:31', '2026-11-05 18:52:31'),
(112, 'client', 2, NULL, '25ad3b728546af7368e25b66', '2237bcbf194d69c9c0c8fb5bc752165031fb0552f0dadfe678f1d109f02a77bc', '2027-01-04 17:24:40', '2026-11-05 20:24:40'),
(120, 'vet', 2, 2, 'c9e715727ba34414289fa2cb', 'f7c4a6c1c687d44b721f1e51639900ccb7322f073eb278c60b60cef4e9ccdc3f', '2027-01-04 19:51:25', '2026-11-05 22:51:25');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `vet_users`
--

CREATE TABLE `vet_users` (
  `id` int(11) NOT NULL,
  `clinic_id` bigint(20) UNSIGNED NOT NULL,
  `nombre` varchar(100) DEFAULT '',
  `apellido` varchar(100) DEFAULT '',
  `username` varchar(100) NOT NULL,
  `email` varchar(190) NOT NULL,
  `role` enum('jefe','doctor','recepcionista') NOT NULL DEFAULT 'jefe',
  `avatar_path` varchar(255) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `vet_users`
--

INSERT INTO `vet_users` (`id`, `clinic_id`, `nombre`, `apellido`, `username`, `email`, `role`, `avatar_path`, `password_hash`, `active`, `created_at`) VALUES
(1, 1, 'Ana', 'Alvarez', 'Ana', 'ana@gmail.com', 'jefe', 'avatars/vet_1_c490163bc9c2.jpg', '$2y$10$76maqxA8dJqDdP.Jy6u/pO6wV20oL6rQ4U/.B8pb9yXrVe6EaWYAG', 1, '2026-10-16 16:23:03'),
(2, 2, 'Teresa', 'Torosa', 'Teresa', 'teresalasanta@gmail.com', 'jefe', 'avatars/vet_2_b6adec787f61.jpg', '$2y$10$WN7VOFtdf33QMSwUJV8IU.7jK9nA5FkvF5tRUwWRvhHVWqM/D03A.', 1, '2026-10-21 03:06:45'),
(3, 3, 'Martin', 'Martinez', 'Martin', 'martindoc@gmail.com', 'jefe', 'avatars/vet_3_e7d02491a011.jpg', '$2y$10$V85fHxC/U.KZ9lBFQy66ZuWgp09wJkXWsMp9OT7j.mVRATHU.p8wS', 1, '2026-10-21 03:08:40'),
(4, 1, 'Thiago', 'Mantoani', 'Thiago Mantoani', 'thiago@gmail.com', 'recepcionista', 'avatars/vet_4_49235243efc2.jpg', '$2y$10$6Z4HOcj.j3/Cly3CBdYqdOZeu0iTS9dgc6z.dmPdNC9WOpxbflffm', 1, '2026-10-21 23:37:38'),
(5, 3, 'Carlos', 'Alvarez', 'Carlos', 'carlitos@gmail.com', 'recepcionista', 'avatars/vet_5_f5f372a49f88.jpg', '$2y$10$UffOQXhO3j30LnkI3UEcX.WTqlRVB77ZrP4RTgUwbmriJWFFSYHL6', 1, '2026-11-04 13:16:58'),
(6, 3, 'Carla', 'Perez', 'Carla', 'carla@gmail.com', 'doctor', 'avatars/vet_6_d086955567ca.jpg', '$2y$10$x3QCqTO07ov2u4OTA13XVOmbg3Ja4HkHFHselmekH5gJ778uwDLxa', 1, '2026-11-04 13:18:05'),
(7, 1, 'Carlos', 'Mendez', 'Carlos1', 'carlos@gmail.com', 'doctor', 'avatars/vet_7_a6504c745ad0.webp', '$2y$10$HUVDzvPCC9.qbJh6ni7b5u1eRX89sjozm1/5BHUSsws5EHoe/Ktdi', 1, '2026-11-04 15:02:14'),
(8, 2, 'Pepe', 'Gonzales', 'Pepe', 'Pepe@gmail.com', 'doctor', 'avatars/vet_8_2f1c447c8de0.webp', '$2y$10$dNGip29MdDVrqkFZ1DkG2OpMV0mcpavLOoFzT0b396GLZ15g9vYnW', 1, '2026-11-05 04:14:29'),
(9, 3, 'Santiago', 'Romero', 'Santiago Romero', 'santiago@gmail.com', 'doctor', 'avatars/vet_9_425629085f9c.webp', '$2y$10$9kpwYu1gDQaaWMuMFQycDeT5NU/CYs.j7retwlAng4/41SUv4avpi', 1, '2026-11-05 18:34:36'),
(10, 3, 'Santiago', 'Perez', 'Roman Martinez', 'aaa@gmail.com', 'recepcionista', NULL, '$2y$10$ZpvgzSwMTzk.MXfAuB0y.OuYDT0RCWKQW2brakgMHq3ZRoMbwNYkO', 1, '2026-11-05 20:52:50');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indices de la tabla `appointments`
--
ALTER TABLE `appointments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `pet_id` (`pet_id`),
  ADD KEY `clinic_id` (`clinic_id`,`appointment_at`);

--
-- Indices de la tabla `audit_log`
--
ALTER TABLE `audit_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `clinic_id` (`clinic_id`),
  ADD KEY `vet_user_id` (`vet_user_id`);

--
-- Indices de la tabla `clients`
--
ALTER TABLE `clients`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `dni` (`dni`);

--
-- Indices de la tabla `clinics`
--
ALTER TABLE `clinics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indices de la tabla `clinic_clients`
--
ALTER TABLE `clinic_clients`
  ADD PRIMARY KEY (`clinic_id`,`client_id`),
  ADD KEY `client_id` (`client_id`);

--
-- Indices de la tabla `consultations`
--
ALTER TABLE `consultations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `clinic_id` (`clinic_id`),
  ADD KEY `vet_user_id` (`vet_user_id`),
  ADD KEY `pet_id` (`pet_id`,`created_at`);

--
-- Indices de la tabla `consultation_files`
--
ALTER TABLE `consultation_files`
  ADD PRIMARY KEY (`id`),
  ADD KEY `consultation_id` (`consultation_id`);

--
-- Indices de la tabla `consultation_medications`
--
ALTER TABLE `consultation_medications`
  ADD PRIMARY KEY (`consultation_id`),
  ADD KEY `medication_id` (`medication_id`);

--
-- Indices de la tabla `medications`
--
ALTER TABLE `medications`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_med_name` (`clinic_id`,`name`);

--
-- Indices de la tabla `pets`
--
ALTER TABLE `pets`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`);

--
-- Indices de la tabla `pet_access_codes`
--
ALTER TABLE `pet_access_codes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pet_id` (`pet_id`,`code`),
  ADD KEY `expires_at` (`expires_at`);

--
-- Indices de la tabla `pet_co_owners`
--
ALTER TABLE `pet_co_owners`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_pet_client` (`pet_id`,`client_id`),
  ADD KEY `pet_id` (`pet_id`),
  ADD KEY `client_id` (`client_id`);

--
-- Indices de la tabla `remember_tokens`
--
ALTER TABLE `remember_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `selector` (`selector`),
  ADD KEY `vet_user_id` (`vet_user_id`);

--
-- Indices de la tabla `vet_users`
--
ALTER TABLE `vet_users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_vet_email` (`clinic_id`,`email`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `admins`
--
ALTER TABLE `admins`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `appointments`
--
ALTER TABLE `appointments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT de la tabla `audit_log`
--
ALTER TABLE `audit_log`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=62;

--
-- AUTO_INCREMENT de la tabla `clients`
--
ALTER TABLE `clients`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `clinics`
--
ALTER TABLE `clinics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `consultations`
--
ALTER TABLE `consultations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `consultation_files`
--
ALTER TABLE `consultation_files`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `medications`
--
ALTER TABLE `medications`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT de la tabla `pets`
--
ALTER TABLE `pets`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `pet_access_codes`
--
ALTER TABLE `pet_access_codes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=38;

--
-- AUTO_INCREMENT de la tabla `pet_co_owners`
--
ALTER TABLE `pet_co_owners`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `remember_tokens`
--
ALTER TABLE `remember_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=125;

--
-- AUTO_INCREMENT de la tabla `vet_users`
--
ALTER TABLE `vet_users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
