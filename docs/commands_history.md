# Commands history (interactive commands recorded)


wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/405/GCF_000001405.39_GRCh38.p13/GCF_000001405.39_GRCh38.p13_protein.faa.gz
wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/405/GCF_000001405.39_GRCh38.p13/GCF_000001405.39_GRCh38.p13_genomic.gff.gz
mv GCF_000001405.39_GRCh38.p13_genomic.gff homo_sapiens.gff
mv GCF_000001405.39_GRCh38.p13_protein.faa homo_sapiens.faa
ls *.faa | cut -f 1 -d "." > 00.list
while read i ; do awk '{print$1}' $i'.faa' > tmp && mv tmp $i'.faa' ;done < 00.list
while read i ; do python -m jcvi.formats.gff bed --type=mRNA --key=ID --primary_only $i'.gff' -o $i'.bed' ;done < 00.list
while read i ; do grep -Ff <(cut -f4 $i'.bed') -w $i'.gff' | awk '{if($3=="CDS")print$9}' | cut -d ";" -f 1,2 | sort | uniq | sed 's/ID=cds-//g' | sed 's/;Parent=rna-/\t/g' > $i'.match' ;done < 00.list
while read i ; do seqkit grep -f <(cut -f1 $i'.match') $i'.faa' > $i'.pep1' ;done < 00.list
while read i ; do seqkit replace -p '(.+)' -r '[116]' -k $i'.match' $i'.pep1' > $i'.pep' ;done < 00.list
sed -i 's/rna-//g' *.bed
while read i ; do python -m jcvi.compara.catalog ortholog pantherophis_guttatus $i --dbtype prot --no_strip_names --cscore=0.5 --no_strip_names ; done < 00.list
while read i ; do python -m jcvi.compara.synteny mcscan pantherophis_guttatus.bed 'pantherophis_guttatus.'$i'.lifted.anchors' --iter=1 -o 'pantherophis_guttatus.'$i'.i1.blocks' ; done < 00.list
cat *.bed > bed
python -m jcvi.formats.base join homo_sapiens.gorilla_gorilla.i1.blocks homo_sapiens.pan_paniscus.i1.blocks homo_sapiens.pan_troglodytes.i1.blocks --noheader | cut -f1,2,4,6 > 01.block
grep SENP3 chr_homo_sapiens.gff | awk '{if($3=="mRNA")print$0}'
grep -n rna-NM_015670.6 01.block
sed -n '140,165p' i1.blocks > blocks
python -m jcvi.graphics.synteny blocks bed blocks.layout --glyphcolor=orthogroup --glyphstyle=arrow --shadestyle=curve
