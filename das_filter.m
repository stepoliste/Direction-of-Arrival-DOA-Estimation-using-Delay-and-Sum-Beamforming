function p_tot = das_filter(stfts, theta, f, t, M, L, c)
d = L/(M-1);
k=0:M-1;
len_t = length(t);
len_theta = length(theta);
p_tot = zeros(length(f), len_t, len_theta);

for l = 1:length(f)
   samples = squeeze(stfts(l, :, :));

   for i = 1:len_t

       for j = 1:len_theta
          
           angle = deg2rad(theta(j));
           freq = f(l);
           a = exp(-1i*2*pi*freq*d*sin(angle)*k/c).';
           p_tot(l, i, j) = compute_pseudo(samples(i,:).', a,M);

       end
   end
end

end