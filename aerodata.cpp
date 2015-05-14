// GET AERODYNAMIC FORCE COEFFICIENTS
void aerodata(IntermediateState alpha, IntermediateState phi,
        IntermediateState Re, IntermediateState p, IntermediateState q,
        IntermediateState r, const double l, IntermediateState V,
        IntermediateState& C_A,
        IntermediateState& C_SF, IntermediateState& C_N,
        IntermediateState& C_L, IntermediateState& C_M,
        IntermediateState& C_SM) {
    IntermediateState Ca, Cn, Cn1, Cnr, Csf1, Cl, Clp, Clphi, Csm1, Csm2,
            Cm, Cmq, Cm0, Cm1;
    IntermediateState c_a, s_a, s_2a, c_2p, s_2p;
    
    // Get coefficient components
    Ca = 1636.4*exp(-1.2515/Re) - 1636.4;
    Cn = 16911*exp(1.0088/Re) - 16907;
    Cn1 = 2.3885*exp(138.7553/Re) - 1.6596;
    Cnr = -4.0471*exp(99.7255/Re) + 3.6854;
    Csf1 = 2.3885*exp(138.7553/Re) - 1.6596;
    Cl = (8.9964e-9)*Re + (8.3333e-8);
    Clp = 0.1056*exp(-0.4015/Re) - 0.1056;
    Clphi = -447.8853*Re + 3333.3;
    Csm1 = (1.3333e-5)*Re + (1.9717-14);
    Csm2 = 7.2642*exp(-1.2278/Re) - 7.2792;
    Cm = (3.3287e-6)*Re + (2.0833e-5);
    Cmq = -4.0471*exp(99.7255/Re) + 3.6854;
    Cm0 = 11.3249*exp(-2.4855/Re) - 11.3933;
    Cm1 = (1.3333e-5)*Re - (2.6818e-14);
    
    // Define trig functions
    c_a = cos(alpha);
    s_a = sin(alpha);
    s_2a = sin(2*alpha);
    c_2p = cos(2*phi);
    s_2p = sin(2*phi);
    
    // Compute force coefficients
	// axial-force coefficient (x)
    C_A = Ca*c_a;
    // side-force coefficient(y)
    C_SF = Csf1*s_a*c_2p;
    // normal-force coefficient(-z)
    C_N = Cn*s_a + Cn1*s_a*s_2p + r*l/(2*V)*Cnr;
	// Rolling-moment coefficient
    C_L = Cl*c_a + Clphi*s_a*s_2p + p*l/(2*V)*Clp;
    // Pitching-moment coefficient
    C_M = Cm*c_a + Cm1*s_a*c_2p + q*l/(2*V)*Cmq*s_a*s_a;
    // Yawing-moment coefficient
    C_SM = Csm1*s_2a*s_2p + Csm2*s_a*c_2p;
}