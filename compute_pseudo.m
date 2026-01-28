function p = compute_pseudo(y, a,M)

R = y*y';
p = (a'*R*a)/(M^2);
end
