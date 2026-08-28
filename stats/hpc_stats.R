################################################################################
# SECTION 1: SV CALLERS ANALYSIS (Adapted for TSV files)
################################################################################

library(dplyr)
library(tidyr)
library(ggplot2)

# Function to read and process a TSV file
read_caller_tsv <- function(file_path, caller_name, cpu_assigned, memory_assigned) {
  
  data <- read.delim(file_path, sep = "\t", header = TRUE, stringsAsFactors = FALSE)
  
  processed_data <- data %>%
    mutate(
      Caller = caller_name,
      # Extract depth number before 'x'
      Depth = as.numeric(sub(".*_(\\d+)x_.*", "\\1", sid)),
      CPU_asigned = cpu_assigned,
      CPU_usage = as.numeric(sub("%.*", "", `CPU.Efficiency`)),
      Time = sapply(`Job.Wall.clock.time`, function(t) {
        parts <- as.numeric(unlist(strsplit(as.character(t), ":")))
        return((parts[1] * 3600 + parts[2] * 60 + parts[3]) / 60)
      }),
      Memory_asigned = memory_assigned,
      # Parse memory handling both GB and MB values
      RAM_usage = ifelse(
        grepl("GB", `Memory.Utilized`),
        as.numeric(sub(" GB.*", "", `Memory.Utilized`)),
        as.numeric(sub(" MB.*", "", `Memory.Utilized`)) / 1024
      )
    ) %>%
    select(Caller, Depth, CPU_asigned, CPU_usage, Time, Memory_asigned, RAM_usage)
  
  return(processed_data)
}

# Read all TSV files (all assigned 24 CPUs)
savana_data  <- read_caller_tsv("savana.tsv", "SAVANA", cpu_assigned = 24, memory_assigned = 400)
severus_data <- read_caller_tsv("severus.tsv", "Severus", cpu_assigned = 24, memory_assigned = 40)
sniffles_data<- read_caller_tsv("sniffles.tsv", "Sniffles2", cpu_assigned = 24, memory_assigned = 40)
cutesv_data  <- read_caller_tsv("cutesv.tsv", "cuteSV", cpu_assigned = 24, memory_assigned = 40)

# Combine all data
hpc_data <- bind_rows(savana_data, severus_data, sniffles_data, cutesv_data)

# Calculate CPU cores used
hpc_data <- hpc_data %>%
  mutate(CPU_cores = CPU_asigned * (CPU_usage / 100))

# Define target depths (20, 30, 45, 60)
target_depths <- c(20, 30, 45, 60)

hpc_data <- hpc_data %>%
  filter(Depth %in% target_depths) %>%
  mutate(Depth = factor(Depth, levels = target_depths, labels = paste0(target_depths, "x")))

# Transform data to long format
hpc_data_long <- hpc_data %>%
  pivot_longer(
    cols = c(CPU_cores, RAM_usage, Time),
    names_to = "Metric", 
    values_to = "Value"
  )

# Order metric levels so CPU Cores is at the top row
hpc_data_long$Metric <- factor(
  hpc_data_long$Metric,
  levels = c("CPU_cores", "RAM_usage", "Time")
)

# Paleta azul homogénea basada en #1D71B8
fill_colors <- c(
  CPU_cores = "#1D71B8",  # Tono principal base
  RAM_usage = "#1A486E",  # Mismo tono (oscuro)
  Time      = "#477FAE"   # Mismo tono (claro)
)

point_colors <- c(
  CPU_cores = "#094A80",  # Contornos/puntos correspondientes
  RAM_usage = "#052A49",
  Time      = "#2C5F8A"
)

# English metric labels
metric_labels <- c(
  CPU_cores = "CPU Cores",
  RAM_usage = "RAM Usage (GB)",
  Time      = "Time (minutes)"
)

# Helper function to dynamically limit CPU_cores panel to 24 while keeping RAM/Time dynamic
custom_y_limits <- function(limits) {
  if (max(limits, na.rm = TRUE) <= 24.5 && max(limits, na.rm = TRUE) > 15) {
    return(c(0, 24))
  } else {
    return(c(0, max(limits, na.rm = TRUE)))
  }
}

# Create SV callers performance plot
hpc_plot <- ggplot(hpc_data_long, aes(x = Depth, y = Value)) +
  geom_boxplot(
    aes(fill = Metric, color = Metric),
    alpha = 0.5,
    outlier.shape = NA
  ) +
  geom_jitter(
    aes(color = Metric),
    width = 0.15,
    height = 0,
    alpha = 0.6
  ) +
  facet_grid(
    rows = vars(Metric), 
    cols = vars(Caller), 
    scales = "free_y",
    drop = FALSE,
    labeller = labeller(Metric = metric_labels)
  ) +
  scale_y_continuous(limits = custom_y_limits, expand = expansion(mult = c(0, 0.05))) +
  labs(x = "Sequencing Depth", y = "") +
  scale_fill_manual(values = fill_colors) +
  scale_color_manual(values = point_colors) +
  theme_bw() +
  theme(
    strip.text = element_text(face = "bold"),
    legend.position = "none"
  )

print(hpc_plot)

# Save the combined data
write.csv(hpc_data, "hpc_data_from_tsv.csv", row.names = FALSE)


################################################################################
# SECTION 2: CALLER ACCURACY ANALYSIS (SIN ETIQUETA EN EL EJE Y)
################################################################################

# 1. Leer datos especificando separador ';' y decimal ','
calls_data <- read.csv("callers_detection.csv", sep = ";", dec = ",", stringsAsFactors = FALSE)

# 2. Filtrar, renombrar y mapear variables
calls_data_clean <- calls_data %>%
  rename(
    Caller = caller,
    Depth = profundidad_secuenciacion
  ) %>%
  mutate(
    # Mapear nombres de callers exactamente como en la Sección 1
    Caller = case_when(
      Caller == "Sniffles" ~ "Sniffles2",
      TRUE ~ Caller
    )
  ) %>%
  filter(Depth %in% target_depths) %>%
  mutate(
    Depth = factor(Depth, levels = target_depths, labels = paste0(target_depths, "x")),
    Caller = factor(Caller, levels = c("cuteSV", "SAVANA", "Severus", "Sniffles2"))
  )

# 3. Transformar a formato largo
calls_data_long <- calls_data_clean %>%
  select(Caller, Depth, Precision, Recall, F1_score) %>%
  pivot_longer(
    cols = c(Precision, Recall, F1_score),
    names_to = "Metric",
    values_to = "Value"
  )

# 4. Configurar el orden de las métricas
calls_data_long$Metric <- factor(
  calls_data_long$Metric, 
  levels = c("Precision", "Recall", "F1_score")
)

# Paletas de colores
fill_colors_accuracy <- c(
  Precision = "#1D71B8",
  Recall    = "#1A486E",
  F1_score  = "#477FAE"
)

point_colors_accuracy <- c(
  Precision = "#094A80",
  Recall    = "#052A49",
  F1_score  = "#2C5F8A"
)

metric_labels_accuracy <- c(
  Precision = "Precision",
  Recall    = "Recall",
  F1_score  = "F1-score"
)

# 5. Generar la gráfica sin etiqueta en el eje Y
calls_plot <- ggplot(calls_data_long, aes(x = Depth, y = Value)) +
  geom_boxplot(
    aes(fill = Metric, color = Metric),
    alpha = 0.5,
    outlier.shape = NA
  ) +
  geom_jitter(
    aes(color = Metric),
    width = 0.15,
    height = 0,
    alpha = 0.6
  ) +
  facet_grid(
    rows = vars(Metric), 
    cols = vars(Caller), 
    scales = "fixed",
    drop = FALSE,
    labeller = labeller(Metric = metric_labels_accuracy)
  ) +
  scale_y_continuous(
    limits = c(0, 1),
    expand = expansion(mult = c(0.02, 0.05))
  ) +
  labs(x = "Sequencing Depth", y = NULL) + # NULL elimina completamente el texto del eje Y
  scale_fill_manual(values = fill_colors_accuracy) +
  scale_color_manual(values = point_colors_accuracy) +
  theme_bw() +
  theme(
    strip.text = element_text(face = "bold"),
    legend.position = "none"
  )

print(calls_plot)

