function inspecionar
% Regenera os gráficos exploratórios e a referência sazonal a partir dos XLSX.
raiz=fileparts(fileparts(mfilename('fullpath'))); f=fullfile(raiz,'figuras');
if ~isfolder(f),mkdir(f);end
a=readmatrix(fullfile(raiz,'dados','ball_pt.xlsx'),'Range','B1:BP3');
assert(all(isfinite(a),'all'));figure;plot(a(3,:),a(1:2,:)');grid on
xlabel('Posição (pol)');ylabel('Tensão (V)');legend('v1','v2');
exportgraphics(gcf,fullfile(f,'tensoes.pdf'),'ContentType','vector');
pif ~isfolder(f),mkdir(f);end
a=readmatrix(fullfile(raiz,'dados','carga_eletrica.xlsx'),'Range','A2:A937');
assert(all(isfinite(pa)));figure;plot(pa);grid on;xlabel('Hora da série');ylabel('Potência ativa (MW)');
exportgraphics(gcf,fullfile(f,'carga.pdf'),'ContentType','vector');
if ~isfolder(fullfile(raiz,'resultados')),mkdir(fullfile(raiz,'resultados'));end
k=(793:936)';medida=pa(k);referencia=pa(k-24);erro=referencia-medida;
writetable(table(k,medida,referencia,erro),fullfile(raiz,'resultados','referencia_sazonal.csv'));
disp(table(mean(erro.^2),sqrt(mean(erro.^2)),100*mean(abs(erro./medida)),'VariableNames',{'MSE','RMSE','MAPE'}))
end
