#!/usr/bin/env python
"""Setup script for CFD Solver Python utilities"""

from setuptools import setup, find_packages
from numpy.distutils.core import Extension, setup

# F2PY extension for Fortran modules
ext_modules = [
    Extension(
        name='cfd_solver.fortran_interface',
        sources=['src/modules/utils_mod.f90'],
        f2py_options=['--quiet'],
    )
]

setup(
    name='cfd_solver',
    version='1.0.0',
    description='Computational Fluid Dynamics Solver',
    author='CFD Development Team',
    author_email='cfd@example.com',
    url='https://github.com/example/cfd_solver',
    
    packages=find_packages('scripts'),
    package_dir={'': 'scripts'},
    
    ext_modules=ext_modules,
    
    install_requires=[
        'numpy>=1.19.0',
        'scipy>=1.5.0',
        'matplotlib>=3.3.0',
        'pyyaml>=5.3.0',
        'h5py>=2.10.0',
        'vtk>=9.0.0',
    ],
    
    extras_require={
        'dev': [
            'pytest>=6.0.0',
            'pytest-cov>=2.10.0',
            'black>=20.8b1',
            'flake8>=3.8.0',
        ],
        'docs': [
            'sphinx>=3.2.0',
            'sphinx-rtd-theme>=0.5.0',
        ],
        'viz': [
            'mayavi>=4.7.0',
            'plotly>=4.14.0',
        ],
    },
    
    entry_points={
        'console_scripts': [
            'cfd-mesh-convert=mesh_converter:main',
            'cfd-plot-results=plot_results:main',
            'cfd-run-tests=run_tests:main',
        ],
    },
    
    classifiers=[
        'Development Status :: 4 - Beta',
        'Intended Audience :: Science/Research',
        'License :: OSI Approved :: MIT License',
        'Programming Language :: Python :: 3',
        'Programming Language :: Python :: 3.7',
        'Programming Language :: Python :: 3.8',
        'Programming Language :: Python :: 3.9',
        'Programming Language :: Fortran',
        'Topic :: Scientific/Engineering :: Physics',
    ],
    
    python_requires='>=3.7',
)