function q06
raiz=fileparts(fileparts(fileparts(mfilename('fullpath'))));
out=fullfile(raiz,'resultados','q06'); if ~isfolder(out),mkdir(out);end
f=fullfile(raiz,'dados','dadosTrafos1.xlsx');
if ~isfile(f),f=fullfile(raiz,'dados','dadosTrafos.xlsx');end
assert(isfile(f),'Falta a planilha de treinamento do óleo.');
abas=sheetnames(f); aba=abas(1);
if any(strcmpi(abas,'tab_treinamento')), aba=abas(find(strcmpi(abas,'tab_treinamento'),1));end
A=lerAba(f,aba,4);
if size(A,2)==5,A=A(:,2:end);end
assert(isequal(size(A),[30 4]) && all(isfinite(A),'all') && isequal(unique(A(:,4)),[-1;1]),'Esperadas 30 linhas com x1,x2,x3,d.');
X=A(:,1:3)'; d=A(:,4)'; mu=mean(X,2); sd=std(X,0,2); assert(all(sd>0)); X=(X-mu)./sd;
referencia=readmatrix(fullfile(raiz,'dados','oleo_teste.csv'));
novas=referencia;
if any(strcmpi(abas,'tab_teste'))
 novas=lerAba(f,abas(find(strcmpi(abas,'tab_teste'),1)),3);
 assert(isequal(size(novas),size(referencia)) && all(abs(novas-referencia)<1e-10,'all'),'Teste divergente do enunciado.');
end
T=(novas'-mu)./sd;
classe=zeros(10,2);
for j=1:2
 rng(168+j,'twister'); net=feedforwardnet(3,'trainlm'); net.divideFcn='dividetrain';
 net.inputs{1}.processFcns={};net.outputs{2}.processFcns={};net.layers{2}.transferFcn='tansig';
 net=configure(net,X,d); net=setwb(net,rand(size(getwb(net))));
 inicial=net; net.trainParam.goal=1e-3;net.trainParam.epochs=500;net.trainParam.showWindow=false;
 [net,tr]=train(net,X,d); classe(:,j)=2*(net(T)'>=0)-1;
 prefixo=fullfile(out,sprintf('T%d_',j));
 for etapa=["inicial","final"]
  rede=net;if etapa=="inicial",rede=inicial;end
  blocos={rede.IW{1,1},rede.b{1},rede.LW{2,1},rede.b{2}};
  nomes=["W1","b1","W2","b2"];
  for k=1:4,writematrix(blocos{k},string(prefixo)+etapa+"_"+nomes(k)+".csv");end
 end
 acerto=mean((net(X)>=0)==(d>=0));epocas=tr.epoch(end);parada=string(tr.stop);
 writetable(table(epocas,parada,acerto),[prefixo 'ajuste.csv']);
 save([prefixo 'rede.mat'],'inicial','net','mu','sd','tr');
 figure;semilogy(tr.epoch,tr.perf);xlabel('Época');ylabel('MSE de treinamento');grid on
 exportgraphics(gcf,[prefixo 'treino.png']);
end
writetable(array2table([novas classe],'VariableNames',{'x1','x2','x3','T1','T2'}),fullfile(out,'classes.csv'));
end

function A=lerAba(arquivo,aba,ncol)
% No arquivo fornecido cada observação inteira ocupa uma célula textual.
celulas=readcell(arquivo,'Sheet',aba);
linhas=string(celulas(2:end,1));
linhas=linhas(~ismissing(linhas) & strlength(strtrim(linhas))>0);
if ~isempty(linhas) && numel(split(strtrim(linhas(1))))==ncol
 A=zeros(numel(linhas),ncol);
 for i=1:numel(linhas)
  campos=regexp(strtrim(char(linhas(i))),'\s+','split');
  assert(numel(campos)==ncol,'Linha com número inesperado de campos.');
  A(i,:)=str2double(strrep(campos,',','.'));
 end
else
 A=readmatrix(arquivo,'Sheet',aba);
 A=A(~all(isnan(A),2),:); A=A(:,~all(isnan(A),1));
end
end
