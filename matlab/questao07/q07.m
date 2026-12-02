function q07
raiz=fileparts(fileparts(fileparts(mfilename('fullpath'))));addpath(fullfile(raiz,'matlab'));
out=fullfile(raiz,'resultados','q07');if ~isfolder(out),mkdir(out);end
pa=readmatrix(fullfile(raiz,'dados','carga_eletrica.xlsx'),'Range','A2:A937')';
assert(numel(pa)==936 && all(isfinite(pa)));
k=25:numel(pa); X=[pa(k-1);pa(k-2);pa(k-24)]; y=pa(k);
% 27 dias para ajuste, 6 dias de validação, 6 dias de teste.
it=find(k<=648);iv=find(k>648 & k<=792);hs=[2 4 8]; candidatos=cell(size(hs));
for j=1:numel(hs)
 [net,~,mu,sd]=ajustar(X,y,it,iv,hs(j),168);
 candidatos{j}=net;
 [ref,prev]=prever(net,mu,sd,pa,648:24:768);
 val(j)=sqrt(mean((prev-ref).^2,'all'));
end
[~,melhor]=min(val);writetable(table(hs',val','VariableNames',{'Ocultos','RMSE_validacao_MW'}),fullfile(out,'validacao.csv'));
for j=1:numel(hs)
 [ref,prev]=prever(candidatos{j},mu,sd,pa,792:24:912); e=prev-ref;
 mse=mean(e.^2,2);rmse=sqrt(mse);mape=100*mean(abs(e./ref),2);
 writetable(table((1:24)',mse,rmse,mape,'VariableNames',{'Hora','MSE','RMSE','MAPE'}),fullfile(out,sprintf('teste_h%d.csv',hs(j))));
 if j==melhor
  net=candidatos{j};save(fullfile(out,'modelo.mat'),'net','mu','sd');
  writematrix([ref(:) prev(:)],fullfile(out,'medida_prevista.csv'));
  figure;plot([ref(:) prev(:)]);legend('Medida','Prevista');xlabel('Hora de teste');ylabel('PA (MW)');exportgraphics(gcf,fullfile(out,'teste.png'));
 end
end
end
function [ref,prev]=prever(net,mu,sd,pa,origens)
prev=zeros(24,numel(origens));ref=prev;
for j=1:numel(origens)
 o=origens(j); historico=pa(o-23:o);
 for h=1:24
  entrada=historico(end-[0 1 23])';
  prev(h,j)=net((entrada-mu)./sd);historico(end+1)=prev(h,j);
 end
 ref(:,j)=pa(o+(1:24))';
end
end
