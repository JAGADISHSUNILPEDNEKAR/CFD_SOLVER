#!/usr/bin/env python
"""
Mesh converter for CFD solver
Converts between different mesh formats
"""

import argparse
import numpy as np
import meshio
import sys


def convert_mesh(input_file, output_file, input_format=None, output_format=None):
    """Convert mesh between different formats"""
    
    print(f"Reading mesh from {input_file}...")
    
    # Read mesh
    if input_format:
        mesh = meshio.read(input_file, file_format=input_format)
    else:
        mesh = meshio.read(input_file)
    
    print(f"Mesh info:")
    print(f"  Points: {mesh.points.shape[0]}")
    print(f"  Cells: {sum(len(cells.data) for cells in mesh.cells)}")
    
    # Convert to native format if requested
    if output_format == 'native':
        write_native_format(mesh, output_file)
    else:
        # Write mesh
        print(f"Writing mesh to {output_file}...")
        if output_format:
            meshio.write(output_file, mesh, file_format=output_format)
        else:
            meshio.write(output_file, mesh)
    
    print("Conversion complete!")


def write_native_format(mesh, output_file):
    """Write mesh in native CFD solver format"""
    
    ndim = mesh.points.shape[1]
    nnodes = mesh.points.shape[0]
    
    # Count cells and faces (simplified)
    ncells = sum(len(cells.data) for cells in mesh.cells)
    nfaces = ncells * 4  # Rough estimate for 2D quads
    
    with open(output_file, 'w') as f:
        # Write dimensions
        f.write(f"{ndim} {nnodes} {ncells} {nfaces}\n")
        
        # Write nodes
        for i, point in enumerate(mesh.points):
            if ndim == 2:
                f.write(f"{point[0]} {point[1]}\n")
            else:
                f.write(f"{point[0]} {point[1]} {point[2]}\n")
        
        # Write cells (simplified for quads/hexes)
        cell_id = 0
        for cell_block in mesh.cells:
            for cell in cell_block.data:
                # Write node indices (1-based for Fortran)
                node_str = ' '.join(str(n+1) for n in cell)
                f.write(f"{node_str}\n")
                cell_id += 1
        
        # Write faces (placeholder - would need proper face extraction)
        # This is a simplified version
        for i in range(nfaces):
            f.write(f"1 2\n")  # Placeholder face nodes
            f.write(f"{i//4 + 1} 0\n")  # Cell indices
        
        # Write boundary info
        f.write("0\n")  # No boundaries defined


def create_simple_mesh(nx, ny, lx, ly, output_file):
    """Create a simple 2D rectangular mesh"""
    
    print(f"Creating {nx}x{ny} mesh...")
    
    # Create points
    x = np.linspace(0, lx, nx)
    y = np.linspace(0, ly, ny)
    xx, yy = np.meshgrid(x, y)
    
    points = np.column_stack([xx.ravel(), yy.ravel()])
    
    # Create cells (quads)
    cells = []
    for j in range(ny-1):
        for i in range(nx-1):
            n1 = j*nx + i
            n2 = n1 + 1
            n3 = n1 + nx + 1
            n4 = n1 + nx
            cells.append([n1, n2, n3, n4])
    
    cells = np.array(cells)
    
    # Create mesh object
    mesh = meshio.Mesh(
        points=points,
        cells=[("quad", cells)]
    )
    
    # Write mesh
    meshio.write(output_file, mesh)
    print(f"Mesh written to {output_file}")


def main():
    parser = argparse.ArgumentParser(description='Mesh converter for CFD solver')
    
    subparsers = parser.add_subparsers(dest='command', help='Commands')
    
    # Convert command
    convert_parser = subparsers.add_parser('convert', help='Convert mesh format')
    convert_parser.add_argument('input', help='Input mesh file')
    convert_parser.add_argument('output', help='Output mesh file')
    convert_parser.add_argument('--input-format', help='Input format')
    convert_parser.add_argument('--output-format', help='Output format')
    
    # Create command
    create_parser = subparsers.add_parser('create', help='Create simple mesh')
    create_parser.add_argument('--nx', type=int, default=41, help='Nodes in x')
    create_parser.add_argument('--ny', type=int, default=41, help='Nodes in y')
    create_parser.add_argument('--lx', type=float, default=1.0, help='Length in x')
    create_parser.add_argument('--ly', type=float, default=1.0, help='Length in y')
    create_parser.add_argument('output', help='Output mesh file')
    
    args = parser.parse_args()
    
    if args.command == 'convert':
        convert_mesh(args.input, args.output, args.input_format, args.output_format)
    elif args.command == 'create':
        create_simple_mesh(args.nx, args.ny, args.lx, args.ly, args.output)
    else:
        parser.print_help()
        sys.exit(1)


if __name__ == '__main__':
    main()