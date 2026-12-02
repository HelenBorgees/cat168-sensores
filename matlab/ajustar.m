function [net,tr,mu,sigma] = ajustar(X,y,it,iv,h,semente)
% Padronização exclusiva do treino. O teste nunca é passado a train.
mu=mean(X(:,it),2); sigma=std(X(:,it),0,2); sigma(sigma==0)=1;
idx=[it(:);iv(:)]'; Z=(X(:,idx)-mu)./sigma;
rng(semente,'twister'); net=fitnet(h,'trainlm');
net.inputs{1}.processFcns={}; net.outputs{2}.processFcns={};
net.divideFcn='divideind'; net.divideParam.trainInd=1:numel(it);
net.divideParam.valInd=numel(it)+(1:numel(iv)); net.divideParam.testInd=[];
net.trainParam.showWindow=false; net.trainParam.max_fail=12;
[net,tr]=train(net,Z,y(:,idx));
end
