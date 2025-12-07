import pandas as pd
from PIL import Image
import numpy as np

def load_definition(definition_file):
    """Load the definition CSV file and create a mapping of province colors to terrain types."""
    print("Loading definition file...")
    definition = pd.read_csv(definition_file, sep=';', header=None, names=[
        "Province ID", "Red", "Green", "Blue", "Type", "Coastal", "Terrain", "Unknown"])
    
    color_to_terrain = {}
    for _, row in definition.iterrows():
        color = (row["Red"], row["Green"], row["Blue"])
        terrain = row["Terrain"]
        color_to_terrain[color] = terrain
    print(f"Loaded {len(color_to_terrain)} province-terrain mappings.")
    return color_to_terrain

def generate_terrain_map(province_map_file, definition_file, terrain_colors, output_file):
    """Generate a terrain map based on province map and definition."""
    print("Loading province map...")
    color_to_terrain = load_definition(definition_file)
    province_map = Image.open(province_map_file)
    province_pixels = np.array(province_map)
    print("Province map loaded.")

    # Create a blank terrain map
    terrain_map = np.zeros_like(province_pixels[:, :, 0:3], dtype=np.uint8)

    # Assign terrain colors based on definition
    print("Processing terrain map...")
    for color, terrain in color_to_terrain.items():
        terrain_color = terrain_colors.get(terrain, (0, 0, 0))  # Default to black if not mapped
        print(f"Assigning terrain for province color {color} as {terrain_color}...")
        mask = (province_pixels[:, :, 0] == color[0]) & \
               (province_pixels[:, :, 1] == color[1]) & \
               (province_pixels[:, :, 2] == color[2])
        terrain_map[mask] = terrain_color

    # Save the terrain map
    terrain_image = Image.fromarray(terrain_map, mode="RGB")
    terrain_image.save(output_file)
    print(f"Terrain map saved to {output_file}")

if __name__ == "__main__":
    # Input files
    province_map_file = "provinces.bmp"  # Your province map file
    definition_file = "definition.csv"   # Your definition file

    # Terrain mapping: {Terrain Type: (R, G, B)}
    terrain_colors = {
        "plains": (86, 124, 27),    
        "forest": (0, 86, 6),       
        "hills": (112, 74, 31),     
        "desert": (206, 169, 99),   
        "mountain": (92, 83, 76),  
        "marsh": (75, 147, 174),    
        "urban": (240, 255, 0),     
        "ocean": (8, 31, 130),      
        "jungle": (255, 0, 127),    
        "lakes": (8, 31, 130),      
    }

    # Output file
    output_file = "terrain.bmp"

    # Generate the terrain map
    generate_terrain_map(province_map_file, definition_file, terrain_colors, output_file)
