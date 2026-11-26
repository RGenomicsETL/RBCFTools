# RBCFTools 1.25-1.1.1.9000 (development version)

## HTSlib, BCFtools and Samtools 1.25

- The bundled HTSlib, BCFtools and Samtools are 1.25. HTSlib 1.25 fixes index
  loading, multi-region iterator cleanup, FORMAT strings with NUL bytes and CRAM
  decoding. BCFtools 1.25 fixes `!~` in filter expressions, which passed every
  record, and `norm` for IUPAC reference codes, `<DUP>` and breakends.
- `tools/getbcftoolsSource.sh` recreates all three trees, and the freeseek/score
  plugins, from checksum-verified archives; `tools/getbcftoolsScoreSource.sh` is
  folded into it. The ISA-L and BCFtools patches are rebased onto 1.25 with
  unchanged content.

## Uncompressed BAM between piped Samtools stages

- The README duplicate-marking example and
  `benchmarks/run-short-read-pipelines.R` pass `-u` to every Samtools stage
  that writes to a pipe. Before, each pipe carried BAM at the default
  compression level. On 16.8 million chr20 records with six cores,
  `sort -n | fixmate -m | sort` took 144 s that way and 69 s with `-u`. The
  published benchmark results were measured before this change.

## Opt-in ISA-L for BGZF blocks

- The bundled HTSlib 1.25 carries the open HTSlib pull request
  [samtools/htslib#1908](https://github.com/samtools/htslib/pull/1908) as
  `tools/patches/htslib-1.25/isal-bgzf.patch`. ISA-L is off by default. Install
  with `--configure-args=--with-isal`, or set `RBCFTOOLS_WITH_ISAL=yes`, to
  build with ISA-L (`libisal-dev`). Then BGZF blocks are decompressed with
  ISA-L, and compression levels 1 and 2 use ISA-L. Other levels still use
  libdeflate, or zlib without libdeflate. The bundled `bgzip`, `tabix`,
  Samtools, BCFtools, FastDup and the R bindings all use it.
  `htslib_feature_string()` and `samtools --version` report `isal=yes` or
  `isal=no`.
- `htslib_libs(static = TRUE)` reports the static dependencies that HTSlib's
  configure recorded in `htslib.pc`, including `-lisal` when it is used.

# RBCFTools 1.24-1.1.1 (2026-10-01)

## Package-specific native HTSlib identity

- Bundled HTSlib uses a package-specific shared-library name and Linux ELF
  symbol versions. The R bindings, bundled DuckDB `bcf_reader` extension, and
  HTSlib plugins resolve to the package's own build while retaining remote-access
  support.
- Load-order tests verify VCF row counts and runtime HTSlib versions for
  RBCFTools and Rduckhts against single-package baselines.

# RBCFTools 1.24-1.1.0 (2026-09-21)

## FastDup and generic executable pipelines

- Added the RBCFTools-patched FastDup 1.0.0 executable. FastDup is built
  against the package's canonical HTSlib 1.24 source; its upstream HTSlib copy
  is excluded.
- Added a hash-locked FastDup vendor receipt and an explicit four-patch overlay
  that supports external HTSlib ownership, fixes signed-16-bit optical
  coordinate overflow, isolates duplicate sets by SAM `LB`, and honors
  `--tagging-policy`. See `ERRATA.md`.
- Added shell-free `pipeline_stage()` and `run_pipeline()` APIs for composing
  bundled executables with external mappers such as BWA or the executable from
  Rminibwa. Streaming stages use operating-system pipes and return every stage's
  exit status; file-dependent FastDup and indexing steps run subsequently as
  one-stage pipelines. `cpu_affinity` now confines every concurrent stage to
  one declared Linux CPU set, and pipeline results report sampled per-stage and
  simultaneous aggregate peak RSS and thread counts plus native wall time.
- Added rendered, executable benchmark reports for the complete 10,110,535-pair
  HG02088 exome and the pinned Zenodo HG002 one-million-pair WGS dataset. The
  runner uses one SMT sibling per physical core, cold-cache timed phases,
  alternating duplicate-marker order, three marker repetitions, BAM/index
  validation, and duplicate-QNAME decision digests.
- Added `fastdup_path()`, `fastdup_bin_dir()`, `fastdup_tools()`, and
  `fastdup_version()`.

## Samtools 1.24

- Added the bundled Samtools 1.24 executable on native Unix builds, compiled
  against the same canonical vendored HTSlib 1.24 source and static library as
  the rest of the package. New `samtools_path()`, `samtools_bin_dir()`,
  `samtools_tools()`, and `samtools_version()` helpers expose the executable.

# RBCFTools 1.24-0.0.3.1

- Fixed installation on systems without the optional SuiteSparse CHOLMOD
  development files by omitting only the `pgs` plugin.
- Upgraded the vendored BCFtools source to 1.24, including the upstream
  `bcftools csq --greedy` behavior used by Talos compatibility workflows.
- Retained the Fedora/GCC 15 vendored-source warning suppression for
  const-qualifier diagnostics.
- Restored the package's shared `libbcftools` build artifact through a small
  reproducible BCFtools 1.24 compatibility patch.

# RBCFTools 1.23-0.0.3.1.9000

- Added a webR/WebAssembly build path that links static HTSlib and omits the
  unsupported command-line `bcftools` and dynamic-plugin side modules.
- Upgraded the vendored HTSlib source to 1.24.

- Vendored `bcftools` score plugin

# RBCFTools 1.23-0.0.3.1

- Fixed `int64_t` format specifier in bcf_reader extension for macOS arm64 compatibility (use `PRId64` from `<inttypes.h>` instead of `%ld`)
- Skip dynamic linking test on macOS due to System Integrity Protection (SIP) stripping `DYLD_LIBRARY_PATH` in subprocesses

# RBCFTools 1.23-0.0.3

- API hardening release, from now on, only bug fixes and performance improvement

# RBCFTools 1.23-0.0.2.9000 (development version)

## Parquet to VCF conversion

- `parquet_to_vcf()` - Convert Parquet files back to VCF/VCF.GZ/BCF format:
  - Uses VCF header stored in Parquet metadata for proper formatting
  - Supports both wide format (one row per variant) and tidy format (one row per variant-sample)
  - Tidy format is automatically pivoted back to wide VCF format
  - Proper handling of array columns (ALT, FILTER, multi-value INFO/FORMAT fields)
  - Auto-indexes output with bcftools (configurable via `index` parameter)
  - Output format determined by file extension (.vcf, .vcf.gz, .bcf)
  - Leverages bundled bcftools for validation and compression

## VCF header metadata in Parquet files

- `vcf_to_parquet_duckdb()` now embeds the full VCF header as Parquet key-value metadata by default:
  - `include_metadata = TRUE` (default) stores the complete VCF header in the Parquet file
  - Preserves all INFO, FORMAT, FILTER definitions, contigs, and sample names
  - Stores `tidy_format` flag indicating data layout ("true" or "false")
  - Enables round-trip back to VCF format by retaining full schema information
  - Also stores RBCFTools version for provenance tracking
  - Use `parquet_kv_metadata(file)` to read the header back from Parquet
  - Not supported with `partition_by` (Parquet limitation for partitioned writes)

- New helper functions:
  - `vcf_header_metadata(file)` - Extract full VCF header and package version
  - `parquet_kv_metadata(file)` - Read key-value metadata from Parquet files

## vcf_open_duckdb

- `vcf_open_duckdb()`**: Open VCF/BCF files as DuckDB tables or views
  - In-memory or file-backed database support
  - **Lazy by default**: `as_view = TRUE` (default) creates instant views that re-read VCF on each query
  - `as_view = FALSE` materializes data to a table for fast repeated queries
  - `tidy_format = TRUE` for one row per variant-sample with SAMPLE_ID column
  - `columns` parameter for selecting specific columns
  - `threads` parameter for parallel loading (requires indexed VCF):
    - For views: Creates UNION ALL of per-contig bcf_read() calls (parallelized at query time)
    - For tables: Loads each chromosome in parallel then unions
    - Falls back to single-threaded with warning if VCF not indexed
  - `partition_by` for creating partitioned tables
  - Returns a `vcf_duckdb` object with connection, table name, and metadata
  - `vcf_close_duckdb()` for proper cleanup
  - Print method shows connection details

## Native tidy_format in bcf_reader extension

- C-level `tidy_format` parameter The DuckDB bcf_reader extension now supports native tidy format output directly at the C level, emitting one row per variant-sample combination with a `SAMPLE_ID` column
  - Much faster than SQL-level UNNEST approach (no intermediate data duplication)
  - Works with projection pushdown - only reads requested columns
  - Integrates with all vcf_*duckdb functions via `tidy_format = TRUE` parameter

- Updated R wrapper functions with `tidy_format` parameter:
  - `vcf_query_duckdb(..., tidy_format = TRUE)` - query in tidy format
  - `vcf_count_duckdb(..., tidy_format = TRUE)` - count variant-sample rows
  - `vcf_schema_duckdb(..., tidy_format = TRUE)` - show tidy schema
  - `vcf_to_parquet_duckdb(..., tidy_format = TRUE)` - export in tidy format
  - `vcf_to_parquet_duckdb_parallel(..., tidy_format = TRUE)` - parallel tidy export
  - `ducklake_load_vcf(..., tidy_format = TRUE)` - load VCF in tidy format to DuckLake

- Removed SQL-based tidy functions (replaced by native `tidy_format` parameter):
  - Removed `vcf_to_parquet_tidy()` 
  - Removed `vcf_to_parquet_tidy_parallel()`
  - Removed `build_tidy_sql()` helper

## Hive-style partitioning for Parquet exports

- `partition_by` parameter for efficient per-sample queries on large cohorts:
  - `vcf_to_parquet_duckdb(..., partition_by = "SAMPLE_ID")` - create Hive-partitioned directory
  - `vcf_to_parquet_duckdb_parallel(..., partition_by = "SAMPLE_ID")` - parallel partitioned export
  - `ducklake_load_vcf(..., partition_by = "SAMPLE_ID")` - load partitioned VCF to DuckLake
  - Creates directory structure like `output_dir/SAMPLE_ID=HG00098/data_0.parquet`
  - DuckDB auto-generates Bloom filters for VARCHAR columns (SAMPLE_ID) for efficient row group pruning
  - Supports multi-column partitioning, e.g. `partition_by = c("CHROM", "SAMPLE_ID")`
  - Ideal for large cohort VCFs exported in tidy format

## DuckLake utilities

- `allow_evolution` parameter for `ducklake_load_vcf()` and `ducklake_register_parquet()` to auto-add new columns via ALTER TABLE
- `ducklake_snapshots()`: list snapshot history
- `ducklake_current_snapshot()`: get current snapshot ID
- `ducklake_set_commit_message()`: set author/message for transactions
- `ducklake_options()`: get DuckLake configuration
- `ducklake_set_option()`: set compression, row group size, etc.
- `ducklake_query_snapshot()`: time travel queries at specific versions
- `ducklake_list_files()`: list Parquet files managed by DuckLake
- `ducklake_merge()`: upsert data using MERGE INTO syntax

## Other changes

- added processx to suggests and use it instead of system2 in docs and tests
- renamed `vcf_query` to `vcf_query_arrow` and vcf_to_parquet to vcf_to_parquet

# RBCFTools 1.23-0.0.2

- renamed `vcf_query` to `vcf_query_arrow` and vcf_to_parquet to vcf_to_parquet
- Version pining release for production testing

# RBCFTools 1.23-0.0.1.9000  (development version)

- bug fixes in the cli argument passing


# RBCFTools 1.23-0.0.1

- First Release to start proper semantic versioning of the Package API

# RBCFTools 1.23-0.0.0.9000 (development version)

- **DuckLake catalog connection abstraction**: Support for DuckDB, SQLite, PostgreSQL, MySQL backends
  - `ducklake_connect_catalog()`: Abstracted connection function for multiple catalog backends
  - `ducklake_create_catalog_secret()`: Create catalog secrets for credential management
  - `ducklake_list_secrets()`: List existing catalog secrets
  - `ducklake_drop_secret()`: Remove catalog secrets
  - `ducklake_update_secret()`: Update existing catalog secrets
  - `ducklake_parse_connection_string()`: Parse DuckLake connection strings

- **DuckDB bcf_reader extension**: Native DuckDB table function for querying VCF/BCF files directly.
  - `bcf_reader_build()`: Build extension from source using package's bundled htslib
  - `vcf_duckdb_connect()`: Create DuckDB connection with extension loaded
  - `vcf_query_duckdb()`: Query VCF/BCF files with SQL

- DuckDB `bcf_reader` extension now auto-parses VEP-style annotations (INFO/CSQ, INFO/BCSQ, INFO/ANN) into typed `VEP_*` columns with all 
transcripts preserved as lists (using a vendored parser); builds remain self-contained with packaged htslib.

- Arrow VCF stream (nanoarrow) now aligns VEP parsing semantics with DuckDB (schema and typing improvements; transcript handling under active development).

- Parallel (contig-based) DuckDB extension Parquet converter.

- Package version reflects bundled htslib/bcftools versions.

- to parquet conversion now support parrallel threading based conversion
- vcf2parquet.R script in inst/

- **VCF to Arrow streaming** via nanoarrow (no `arrow` package required):
  - `vcf_open_arrow()`: Open VCF/BCF as Arrow array stream
  - `vcf_to_arrow()`: Convert to data.frame/tibble/batches
  - `vcf_to_parquet()`: Export to Parquet format via DuckDB
  - `vcf_to_arrow_ipc()`: Export to Arrow IPC format (streaming, no memory overhead)
  - `vcf_query()`: SQL queries on VCF files via DuckDB

- **Streaming mode for large files**: `vcf_to_parquet(..., streaming = TRUE)` 
  streams VCF -> Arrow IPC -> Parquet without loading into R memory.
  Requires DuckDB nanoarrow extension (auto-installed on first use).

- **INFO and FORMAT field extraction**:
  - INFO fields properly parsed in Arrow streams as nested `INFO` data.frame column
  - FORMAT fields extracted as nested `samples` data.frame with sample names as columns
  - Proper GT field decoding (genotype integers to strings like "0|0", "0/1")
  - List-type FORMAT fields (AD, GL, PL) correctly extracted as Arrow list arrays
  - Header sanity checking based on VCF spec (matching htslib's `bcf_hdr_check_sanity()`)
  - R warnings emitted when correcting non-conformant headers

- bundles htslib/bcftools cli and libraries
