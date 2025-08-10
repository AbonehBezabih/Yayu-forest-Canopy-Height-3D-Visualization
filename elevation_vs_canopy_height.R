
install.packages("tidyverse")
# Load the necessary libraries for plotting and data manipulation
library(tidyverse)

# --- 1. Load the Data ---
topo_data <- read_csv("D:/new 3D analysis/Validation_Data_with_Topography.csv")

# --- 2. Prepare the Data (Group Aspect into Cardinal Directions) ---
# The 'aspect' band is in degrees (0-360). Let's group it for the box plot.
# We also create it as a 'factor' to control the order in the plot (N, E, S, W).
analysis_data <- topo_data %>%
  mutate(
    aspect_cardinal = case_when(
      aspect > 337.5 | aspect <= 22.5 ~ "North",
      aspect > 22.5  & aspect <= 112.5 ~ "East",
      aspect > 112.5 & aspect <= 202.5 ~ "South",
      aspect > 202.5 & aspect <= 292.5 ~ "West",
      aspect > 292.5 & aspect <= 337.5 ~ "North"
    ),
    aspect_cardinal = factor(aspect_cardinal, levels = c("North", "East", "South", "West"))
  )

# --- 3. Create the Plots ---

# PLOT 1: Canopy Height vs. Elevation
plot_elevation <- ggplot(analysis_data, aes(x = elevation, y = rh98)) +
  geom_point(alpha = 0.4, color = "darkgreen") + # Use semi-transparent points
  geom_smooth(method = "loess", color = "black", se = FALSE) + # Add a smooth trend line
  labs(
    title = "Canopy Height vs. Elevation in Yayu Forest",
    subtitle = "Relationship between GEDI rh98 and SRTM Elevation",
    x = "Elevation (meters)",
    y = "Canopy Height (rh98, meters)"
  ) +
  theme_minimal()

# PLOT 2: Canopy Height vs. Slope
plot_slope <- ggplot(analysis_data, aes(x = slope, y = rh98)) +
  geom_point(alpha = 0.4, color = "darkblue") +
  geom_smooth(method = "loess", color = "black", se = FALSE) +
  labs(
    title = "Canopy Height vs. Slope in Yayu Forest",
    subtitle = "Relationship between GEDI rh98 and SRTM Slope",
    x = "Slope (degrees)",
    y = "Canopy Height (rh98, meters)"
  ) +
  theme_minimal()

# PLOT 3: Canopy Height vs. Aspect (Box Plot)
plot_aspect <- ggplot(analysis_data, aes(x = aspect_cardinal, y = rh98, fill = aspect_cardinal)) +
  geom_boxplot() +
  labs(
    title = "Canopy Height by Cardinal Aspect in Yayu Forest",
    subtitle = "Distribution of GEDI rh98 across different slope aspects",
    x = "Cardinal Aspect",
    y = "Canopy Height (rh98, meters)"
  ) +
  theme_minimal() +
  theme(legend.position = "none") # Hide the redundant legend

# --- 4. Display the Plots ---
print(plot_elevation)
print(plot_slope)
print(plot_aspect)

