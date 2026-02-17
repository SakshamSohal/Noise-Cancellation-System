clc
clear all
% Loading audio signal
[clean_speech, Fs] = audioread("Main Audio.wav");
clean_speech = clean_speech(:,1);
% Loading noise signal
[noise_source, fs_noise] = audioread("Noisy Signal.wav")
noise_source = noise_source(:,1);
% Sample rates check
if Fs ~= fs_noise
    disp('Resampling noise to match speech...');
    noise_source = resample(noise_source, Fs, fs_noise);
end
% Length match check
L = min(length(clean_speech), length(noise_source));
clean_speech = clean_speech(1:L);
noise_source = noise_source(1:L);
% Create Primary and Reference Input
primary_mic = clean_speech + noise_source;
ref_input = noise_source;
%function [mse]= myLMS(N,K,mu,d,np,exp_no)
K=32;
% np=-70;
exp_no=1; % training sequence
N=L; % constant
mu=0.01;% convergence factor
% n=1:N; % n is the no of iterarion
d=0; % delay
mse=zeros(1,N);%MSE row matrix
w=zeros(1,K);



 %h1= [ 0.1489   -0.1388   -0.2447    0.2346    0.2346   -0.2447   -0.1388    0.1489    0.0367   -0.0128    0.0111   -0.0692   -0.0088    0.0584  -0.0012    0.0022];


s=zeros(1,K);
s1=zeros(1, 3*K);
err=zeros(1, 3*K);
output_signal = zeros(1, N); % Array to save cleaned audio

% for k=1:K
% h(1,k)=h1(1,k);
% end

for i=1:exp_no
    for j=1:N
        for k=1:3*K-1
            s1(3*K+1-k)=s1(3*K-k);
            err(3*K+1-k)=err(3*K-k);
        end
        % p=rand-0.5;
        p = ref_input(j); % Load sample from input file
        % noise=nc*p;
        s1(1)=p;
        s=s1(1:K);
        % v=s*h'+noise; % desired response
        v = primary_mic(j);
        u=s*w';
        err(1)=u-v;
        output_signal(j) = err(1); % Stored for playback
        mse(j)=mse(j)+err(1)*err(1);
        for k=1:K
        w(k)=w(k)-mu*err(1+d)*s1(k+d);
        end
    end
end
for j=1:N
    % mse(j)=mse(j)/exp_no;
    mse(j)=10*log10(mse(j));
end
% MSE Plot
xlabel('Sample Number');
ylabel('MSE (dB)');
title('Noise Cancellation Performance');
plot(mse, 'b');
% Noisy Input
disp('Playing Noisy Input...');
soundsc(primary_mic, Fs);
pause(L/Fs + 1);

% Cleaned Output 
disp('Playing Filtered Output...');
soundsc(-output_signal, Fs); 

% Visualization
figure;
subplot(3,1,1); plot(primary_mic); title('Primary Mic (Speech + Noise)');
subplot(3,1,2); plot(-output_signal); title('LMS Error (Cleaned Speech)');
subplot(3,1,3); plot(10*log10(mse)); title('MSE (Convergence)');