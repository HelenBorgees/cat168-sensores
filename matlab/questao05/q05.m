function q05
raiz=fileparts(fileparts(fileparts(mfilename('fullpath')))); addpath(fullfile(raiz,'matlab'));
out=fullfile(raiz,'resultados','q05'); if ~isfolder(out),mkdir(out);end
A=readmatrix(fullfile(raiz,'dados','ball_pt.xlsx'),'Range','B1:BP3');
assert(isequal(size(A),[3 67]) && all(isfinite(A),'all'));
X=A(1:2,:); y=A(3,:); n=numel(y);
% Os extremos permanecem no treino. Intercalação avalia interpolação.
iv=3:5:n-1; teste=4:5:n-1; it=setdiff(1:n,[iv teste]);
hs=[2 3 5 8]; val=zeros(size(hs)); nets=cell(size(hs));
for j=1:numel(hs)
 [nets{j},~,mu,sigma]=ajustar(X,y,it,iv,hs(j),168);
 val(j)=sqrt(mean((nets{j}((X(:,iv)-mu)./sigma)-y(iv)).^2));
end
% Menor arquitetura a até 5% do menor RMSE de validação.
j=find(val<=1.05*min(val),1); net=nets{j}; h=hs(j);
prev=net((X(:,teste)-mu)./sigma); erro=prev-y(teste);
writetable(table(hs',val','VariableNames',{'Ocultos','RMSE_validacao_pol'}),fullfile(out,'candidatos.csv'));
writematrix([teste' y(teste)' prev' erro'],fullfile(out,'teste_indice_medido_estimado_erro.csv'));
writetable(table(h,mean(abs(erro)),sqrt(mean(erro.^2)),max(abs(erro)), 'VariableNames',{'Ocultos','MAE','RMSE','MaxAbs'}),fullfile(out,'metricas.csv'));
save(fullfile(out,'modelo.mat'),'net','mu','sigma','it','iv','teste');
figure; plot(y(teste),y(teste),'k--',y(teste),prev,'o'); axis equal; grid on
xlabel('Posição medida (pol)');ylabel('Posição estimada (pol)');exportgraphics(gcf,fullfile(out,'teste.png'));
end
