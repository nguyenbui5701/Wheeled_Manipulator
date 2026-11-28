function t001_json(path,data)
fid=fopen(path,'w','n','UTF-8');
assert(fid>=0,'T001:ReceiptOpen','Cannot write %s',path);
c=onCleanup(@()fclose(fid));
fprintf(fid,'%s\n',jsonencode(data,'PrettyPrint',true));
end
