FROM rocker/tidyverse:4.5.1 as base

RUN mkdir /home/rstudio/project
WORKDIR /home/rstudio/project

RUN mkdir -p renv
COPY renv.lock renv.lock
COPY .Rprofile .Rprofile
COPY renv/activate.R renv/activate.R
COPY renv/settings.json renv/settings.json

RUN mkdir renv/.cache
ENV RENV_PATHS_CACHE=renv/.cache

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    libnode-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    && rm -rf /var/lib/apt/lists/*

ENV DOWNLOAD_STATIC_LIBV8=1
RUN Rscript -e "install.packages('V8', type = 'source', repos = 'https://cloud.r-project.org')"

RUN Rscript -e "renv::restore(prompt = FALSE)"

FROM rocker/tidyverse:4.5.1

RUN mkdir /home/rstudio/project

WORKDIR /home/rstudio/project
COPY --from=base /home/rstudio/project .

COPY Makefile /home/rstudio/project
COPY report.Rmd /home/rstudio/project
COPY README.md /home/rstudio/project

RUN mkdir code output data report

COPY data data
COPY code code
CMD make && mv "report.html" report/