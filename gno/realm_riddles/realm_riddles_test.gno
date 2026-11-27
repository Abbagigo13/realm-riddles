package realm_riddles

import "testing"

func TestSolvePersistsOrderedProgressPerSigner(cur realm, t *testing.T) {
	owner := address("g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5")
	testing.SetOriginCaller(owner)
	if CountMarks(GetPassport(owner)) != 0 {
		t.Fatal("expected a new passport")
	}

	if marks := Solve(cross(cur), "memory", "realm_scope"); marks != 1 {
		t.Fatalf("expected 1 mark after Memory Grove, got %d", marks)
	}
	if marks := Solve(cross(cur), "paths", "realm_path"); marks != 2 {
		t.Fatalf("expected 2 marks after Path Library, got %d", marks)
	}
	if marks := Solve(cross(cur), "calling", "realm_call"); marks != 3 {
		t.Fatalf("expected 3 marks after Calling Bridge, got %d", marks)
	}

	other := address("g1dvqd8qgvavqayxklzfdmccd2eps263p43pu2c6")
	testing.SetOriginCaller(other)
	if CountMarks(GetPassport(other)) != 0 {
		t.Fatal("progress must be isolated for each signer address")
	}
	if marks := Solve(cross(cur), "memory", "realm_scope"); marks != 1 {
		t.Fatalf("expected the second signer to start at 1 mark, got %d", marks)
	}

	if CountMarks(GetPassport(owner)) != 3 {
		t.Fatal("the first signer's three marks must remain unchanged")
	}
}
