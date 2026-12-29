# ==============================================================================
# PROYECTO 1 - CASO OSTEORED
# ANEXO B y D: Carga, Preparación de Datos y Modelización Estadística
# Autora: Luana Cano Ferreira de Morais
# Equipo: 04_Bliss
# Fecha: Octubre 2026
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. CARGA DE PAQUETES
# ------------------------------------------------------------------------------
# Se cargan las librerías necesarias para la manipulación de datos y modelización.
library(tidyverse)  # Manipulación y limpieza de datos (dplyr, ggplot2, etc.)
library(lme4)       # Modelos Mixtos (GLMM) para efectos aleatorios
library(survival)   # Análisis de supervivencia
library(nnet)       # Modelos logísticos multinomiales
library(MASS)       # Modelos logísticos ordinales

# ------------------------------------------------------------------------------
# 2. ANEXO B: CARGA DE DATOS
# ------------------------------------------------------------------------------
# Carga del dataset principal proporcionado por la clínica OsteoRed.
datos_osteored <- readRDS("datos/osteored.rds") # Ajusta la ruta si es necesario

# ------------------------------------------------------------------------------
# 3. ANEXO D: LIMPIEZA Y PREPARACIÓN DE DATOS
# ------------------------------------------------------------------------------
# Formateo de variables, tratamiento de NA's y definición de factores.
datos_limpios <- datos_osteored %>%
  mutate(
    # Conversión de variables categóricas a factores con niveles definidos
    tratamiento = factor(tratamiento, levels = c("Control", "Tratamiento_A", "Tratamiento_B")),
    clinica = factor(clinica), # 24 clínicas (efecto aleatorio)
    estadio = factor(estadio, levels = c("Leve", "Moderado", "Grave"), ordered = TRUE),
    
    # Tratamiento de censura a la derecha (pacientes que no se fracturaron durante el estudio)
    estado_fractura = ifelse(is.na(tiempo_fractura), 0, 1) 
  )

# ------------------------------------------------------------------------------
# 4. EXPANSIÓN PERSONA-PERIODO (PREPARACIÓN PARA MODELOS DE SUPERVIVENCIA)
# ------------------------------------------------------------------------------
# Se reestructura el dataset para analizar el riesgo a lo largo del tiempo.
datos_persona_periodo <- datos_limpios %>%
  uncount(tiempo_seguimiento, .id = "periodo") %>%
  mutate(
    fractura_en_periodo = ifelse(periodo == tiempo_seguimiento & estado_fractura == 1, 1, 0)
  )

# ------------------------------------------------------------------------------
# 5. MODELIZACIÓN ESTADÍSTICA (GLM, ORDINAL, MULTINOMIAL)
# ------------------------------------------------------------------------------

# MODELO 1: GLM Binario (Enlace Cloglog para datos de supervivencia discretizados)
# Justificación: Permite modelar el tiempo hasta el evento asumiendo riesgos proporcionales.
modelo_cloglog <- glm(
  fractura_en_periodo ~ tratamiento + edad + densidad_osea + as.factor(periodo), 
  family = binomial(link = "cloglog"), 
  data = datos_persona_periodo
)
summary(modelo_cloglog)

# MODELO 2: Regresión Ordinal (Estadios de la enfermedad)
# Justificación: La variable respuesta tiene un orden natural (Leve < Moderado < Grave).
modelo_ordinal <- polr(
  estadio ~ tratamiento + edad + densidad_osea, 
  data = datos_limpios, 
  Hess = TRUE
)
summary(modelo_ordinal)

# ------------------------------------------------------------------------------
# 6. MODELOS MIXTOS (GLMM) - HETEROGENEIDAD DE LAS CLÍNICAS
# ------------------------------------------------------------------------------
# Justificación: Integra la variabilidad (efectos aleatorios) de las 24 clínicas.
modelo_mixto <- glmer(
  fractura_en_periodo ~ tratamiento + edad + densidad_osea + (1 | clinica), 
  family = binomial(link = "cloglog"), 
  data = datos_persona_periodo,
  control = glmerControl(optimizer = "bobyqa")
)
summary(modelo_mixto)

# Cálculo del Coeficiente de Correlación Intraclase (ICC)
# Varianza explicada por la diferencia entre las clínicas
varianza_clinica <- as.numeric(VarCorr(modelo_mixto))
icc <- varianza_clinica / (varianza_clinica + (pi^2 / 3)) # (pi^2/3) es la varianza logística estándar
print(paste("ICC:", round(icc, 4)))

# ------------------------------------------------------------------------------
# 7. SELECCIÓN DE MODELOS Y VALIDACIÓN (AIC / DGP)
# ------------------------------------------------------------------------------
# Comparación de modelos utilizando el Criterio de Información de Akaike (AIC)
AIC(modelo_cloglog, modelo_mixto)

# (El análisis de validación contra el Proceso Generador de Datos - DGP se 
# detalla en los comentarios del informe técnico QMD).