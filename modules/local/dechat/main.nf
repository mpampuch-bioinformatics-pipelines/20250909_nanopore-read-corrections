// DeChat: Repeat and haplotype aware error correction in nanopore sequencing reads
// This module implements DeChat error correction for ONT reads with optional HiFi/NGS correction

process DECHAT {
    tag "${meta.id}"
    label 'process_high'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container
        ? 'https://depot.galaxyproject.org/singularity/dechat:1.0.1--h56e2c18_1'
        : 'biocontainers/dechat:1.0.1--h56e2c18_1'}"

    input:
    tuple val(meta), path(reads)
    path hifi_reads

    output:
    tuple val(meta), path("*.ec.fa"), emit: corrected_reads
    tuple val(meta), path("*.precorrected.fa"), emit: precorrected_reads
    path "versions.yml", emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def hifi_args = hifi_reads && hifi_reads.size() > 0 ? "-d ${hifi_reads}" : ""

    """
    dechat \\
        ${args} \\
        -i ${reads} \\
        -o ${prefix} \\
        -t ${task.cpus} \\
        ${hifi_args}

    mv recorrected.fa ${prefix}.precorrected.fa

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        dechat: \$(dechat --version 2>&1 | head -n1 | sed 's/^.*version //' || echo "1.0.1")
    END_VERSIONS
    """

    stub:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    echo ${args}
    
    # Create stub output files that DeChat would generate
    touch ${prefix}.ec.fa
    touch ${prefix}.precorrected.fa

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        dechat: \$(dechat --version 2>&1 | head -n1 | sed 's/^.*version //' || echo "1.0.1")
    END_VERSIONS
    """
}
