# 1. LOAD ALL NECESSARY LIBRARIES
#    Run this part every time you start a new R session.
library(terra)
library(rayshader)
library(ggplot2)
library(ggspatial)


# 2. LOAD YOUR DATA (ensure these files are in your working directory)
dem_raster <- rast("D:/Yayu_forest_project/data_for_R/Yayu_DEM_MAP.tif")
chm_raster <- rast("D:/Yayu_forest_project/data_for_R/Yayu_CHM.tif")
dsm_raster <- dem_raster + chm_raster
dsm_matrix <- raster_to_matrix(dsm_raster)

# Create the base map texture
hillshade <- dsm_matrix %>%
  sphere_shade(texture = "desert", sunangle = 315) %>%
  add_water(detect_water(dsm_matrix), color = "desert")

# Create shadow layers
shadow <- ray_shade(dsm_matrix, zscale = 10, sunangle = 315, lambert = TRUE)
amb_shadow <- ambient_shade(dsm_matrix, zscale = 10)

# Add shadows to the base map
hillshade <- hillshade %>%
  add_shadow(shadow, max_darken = 0.5) %>%
  add_shadow(amb_shadow, max_darken = 0)


# 3. OPEN THE 3D PLOTTING WINDOW
#    This command creates the interactive window that other elements are added to.
plot_3d(
  hillshade,
  dsm_matrix,
  zscale = 10,
  fov = 0,
  theta = 135,
  phi = 35,
  windowsize = c(1000, 800),
  zoom = 0.6
)


# 4. ADD ALL YOUR MAP ELEMENTS TO THE OPEN WINDOW
#    Because you ran `library(rayshader)` above, these functions will now be found.

# Add Title
render_label(
  dsm_matrix, text = "3D Canopy Height Map", x = 50, y = 180, z = 1500,
  zscale = 10, textsize = 2, textcolor = "white", linecolor = "black", linewidth = 4
)

# Add Scale Bar
render_scalebar(
  limits = c(0, 1000, 2000), label_unit = "m",
  position = "E", color_first = "white", color_second = "black"
)

# Create and Add North Arrow
north_arrow_plot <- ggplot() +
  annotation_north_arrow(
    location = "tr", which_north = "true",
    style = north_arrow_orienteering(fill = c("black", "white"), text_col = "black")
  ) +
  theme_void() +
  coord_sf(expand = FALSE)

# This is the function that was causing the error. It should work now.
render_gg(north_arrow_plot, width = 0.1, x = 0.9, y = 0.9)


# 5. SAVE THE FINAL IMAGE
render_snapshot(filename = "final_3d_map.png", title_text = "My Forest Area | 3D Visualization",
                vignette = 0.1, title_bar_color = "black")


# 6. CLOSE THE 3D WINDOW
rgl::rgl.close()

# Just run this part
plot_3d(
  hillshade,
  dsm_matrix,
  zscale = 10,
  windowsize = c(1200, 800)
)
# Add your scale bar too
render_scalebar(limits = c(0, 1000), label_unit = "m")
# Type this into the console while the window is open
render_snapshot(filename = "My_Perfect_Angle_Map2.png")
getwd()
