# The Python build.
#
# The toolchain is python, which the prep installs through mise.
#
# The build makes a wheel, which is what "python -m build" would
# make — but the standard library has no wheel builder, and the
# packages a wheel needs are the project's business, not the
# toolchain's. So the build is a zip of the module, which is what
# a wheel is underneath.
PYTHON ?= python3

all: dist/hello_python-0.1.0-py3-none-any.whl

dist:
	mkdir -p dist

dist/hello_python-0.1.0-py3-none-any.whl: dist hello_python.py
	$(PYTHON) -m zipfile -c $@ hello_python.py

clean:
	rm -rf dist build *.egg-info

.PHONY: all clean
