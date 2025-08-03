#!/usr/bin/env python
"""
Plot CFD results from VTK or CSV files
"""

import argparse
import numpy as np
import matplotlib.pyplot as plt
from matplotlib import cm
import pandas as pd
import vtk
from vtk.util import numpy_support
import glob
import os


def read_vtk_file(filename):
    """Read VTK file and extract data"""
    reader = vtk.vtkDataSetReader()
    reader.SetFileName(filename)
    reader.Update()
    
    data = reader.GetOutput()
    
    # Extract points
    points = numpy_support.vtk_to_numpy(data.GetPoints().GetData())
    
    # Extract cell data
    cell_data = {}
    for i in range(data.GetCellData().GetNumberOfArrays()):
        name = data.GetCellData().GetArrayName(i)
        array = data.GetCellData().GetArray(i)
        cell_data[name] = numpy_support.vtk_to_numpy(array)
    
    return points, cell_data


def read_csv_file(filename):
    """Read CSV file"""
    return pd.read_csv(filename)


def plot_contour(x, y, z, title, output_file=None):
    """Create contour plot"""
    fig, ax = plt.subplots(figsize=(10, 8))
    
    # Create contour plot
    levels = 20
    contour = ax.tricontourf(x, y, z, levels=levels, cmap=cm.viridis)
    
    # Add colorbar
    cbar = fig.colorbar(contour, ax=ax)
    cbar.set_label(title)
    
    # Labels and title
    ax.set_xlabel('X')
    ax.set_ylabel('Y')
    ax.set_title(title)
    ax.set_aspect('equal')
    
    if output_file:
        plt.savefig(output_file, dpi=300, bbox_inches='tight')
    else:
        plt.show()
    
    plt.close()


def plot_velocity_vectors(x, y, u, v, title, output_file=None):
    """Create velocity vector plot"""
    fig, ax = plt.subplots(figsize=(10, 8))
    
    # Subsample for clarity
    skip = 5
    x_sub = x[::skip]
    y_sub = y[::skip]
    u_sub = u[::skip]
    v_sub = v[::skip]
    
    # Create quiver plot
    ax.quiver(x_sub, y_sub, u_sub, v_sub, scale=20, width=0.002)
    
    # Labels and title
    ax.set_xlabel('X')
    ax.set_ylabel('Y')
    ax.set_title(title)
    ax.set_aspect('equal')
    
    if output_file:
        plt.savefig(output_file, dpi=300, bbox_inches='tight')
    else:
        plt.show()
    
    plt.close()


def plot_line_data(x, y, xlabel, ylabel, title, output_file=None):
    """Create line plot"""
    fig, ax = plt.subplots(figsize=(10, 6))
    
    ax.plot(x, y, 'b-', linewidth=2)
    ax.grid(True, alpha=0.3)
    
    ax.set_xlabel(xlabel)
    ax.set_ylabel(ylabel)
    ax.set_title(title)
    
    if output_file:
        plt.savefig(output_file, dpi=300, bbox_inches='tight')
    else:
        plt.show()
    
    plt.close()


def plot_convergence_history(log_file, output_file=None):
    """Plot convergence history from log file"""
    timesteps = []
    residuals = []
    
    with open(log_file, 'r') as f:
        for line in f:
            if 'Residual' in line:
                parts = line.split()
                for i, part in enumerate(parts):
                    if part == 'iteration':
                        timesteps.append(int(parts[i+1]))
                    elif part == 'Residual':
                        residuals.append(float(parts[i+2]))
    
    if timesteps and residuals:
        fig, ax = plt.subplots(figsize=(10, 6))
        ax.semilogy(timesteps, residuals, 'b-', linewidth=2)
        ax.grid(True, alpha=0.3)
        ax.set_xlabel('Iteration')
        ax.set_ylabel('Residual')
        ax.set_title('Convergence History')
        
        if output_file:
            plt.savefig(output_file, dpi=300, bbox_inches='tight')
        else:
            plt.show()
        
        plt.close()


def create_animation(file_pattern, output_file='animation.gif'):
    """Create animation from multiple timesteps"""
    import matplotlib.animation as animation
    
    files = sorted(glob.glob(file_pattern))
    if not files:
        print(f"No files found matching pattern: {file_pattern}")
        return
    
    # Read first file to get structure
    if files[0].endswith('.vtk'):
        points, cell_data = read_vtk_file(files[0])
        x = points[:, 0]
        y = points[:, 1]
    else:
        df = read_csv_file(files[0])
        x = df['x'].values
        y = df['y'].values
    
    fig, ax = plt.subplots(figsize=(10, 8))
    
    def animate(frame):
        ax.clear()
        
        if files[frame].endswith('.vtk'):
            _, cell_data = read_vtk_file(files[frame])
            z = cell_data.get('pressure', cell_data.get('velocity', None))
            if z is not None and len(z.shape) > 1:
                z = np.linalg.norm(z, axis=1)
        else:
            df = read_csv_file(files[frame])
            z = df['p'].values
        
        contour = ax.tricontourf(x, y, z, levels=20, cmap=cm.viridis)
        ax.set_xlabel('X')
        ax.set_ylabel('Y')
        ax.set_title(f'Time Step {frame}')
        ax.set_aspect('equal')
        
        return contour,
    
    anim = animation.FuncAnimation(fig, animate, frames=len(files), 
                                 interval=200, blit=False)
    
    anim.save(output_file, writer='pillow')
    print(f"Animation saved to {output_file}")


def main():
    parser = argparse.ArgumentParser(description='Plot CFD results')
    parser.add_argument('input', help='Input file or directory')
    parser.add_argument('--output', help='Output file')
    parser.add_argument('--type', choices=['contour', 'vectors', 'line', 'convergence', 'animation'],
                       default='contour', help='Plot type')
    parser.add_argument('--variable', default='pressure', help='Variable to plot')
    parser.add_argument('--timestep', type=int, help='Timestep to plot')
    
    args = parser.parse_args()
    
    if os.path.isdir(args.input):
        # Find files in directory
        pattern = os.path.join(args.input, '*.vtk')
        files = sorted(glob.glob(pattern))
        if not files:
            pattern = os.path.join(args.input, '*.csv')
            files = sorted(glob.glob(pattern))
        
        if args.type == 'animation':
            create_animation(pattern, args.output or 'animation.gif')
        elif files:
            # Plot specific timestep or last one
            if args.timestep is not None and args.timestep < len(files):
                file_to_plot = files[args.timestep]
            else:
                file_to_plot = files[-1]
            
            print(f"Plotting {file_to_plot}...")
            plot_single_file(file_to_plot, args)
    else:
        plot_single_file(args.input, args)


def plot_single_file(filename, args):
    """Plot a single file"""
    if filename.endswith('.vtk'):
        points, cell_data = read_vtk_file(filename)
        x = points[:, 0]
        y = points[:, 1]
        
        if args.type == 'contour':
            if args.variable in cell_data:
                z = cell_data[args.variable]
                if len(z.shape) > 1:  # Vector data
                    z = np.linalg.norm(z, axis=1)
                plot_contour(x, y, z, args.variable, args.output)
            else:
                print(f"Variable {args.variable} not found in data")
                print(f"Available variables: {list(cell_data.keys())}")
        
        elif args.type == 'vectors' and 'velocity' in cell_data:
            vel = cell_data['velocity']
            plot_velocity_vectors(x, y, vel[:, 0], vel[:, 1], 
                                'Velocity Vectors', args.output)
    
    elif filename.endswith('.csv'):
        df = read_csv_file(filename)
        
        if args.type == 'contour':
            plot_contour(df['x'], df['y'], df[args.variable], 
                       args.variable, args.output)
        elif args.type == 'vectors':
            plot_velocity_vectors(df['x'], df['y'], df['u'], df['v'],
                                'Velocity Vectors', args.output)
    
    elif args.type == 'convergence':
        plot_convergence_history(filename, args.output)


if __name__ == '__main__':
    main()