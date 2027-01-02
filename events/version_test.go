package events

import (
	"runtime/debug"
	"testing"
)

func TestProtoVersionOf(t *testing.T) {
	dep := func(v string, repl *debug.Module) *debug.BuildInfo {
		return &debug.BuildInfo{
			Main: debug.Module{Path: "github.com/virtmm/svmm-agent"},
			Deps: []*debug.Module{{Path: "example.com/x", Version: "v9.9.9"}, {Path: modulePath, Version: v, Replace: repl}},
		}
	}
	cases := map[string]struct {
		bi   *debug.BuildInfo
		want string
	}{
		"a release":         {dep("v0.14.0", nil), "0.14.0"},
		"a pseudo-version":  {dep("v0.14.1-0.20270102101010-abcdef123456", nil), "devel"},
		"replaced by a dir": {dep("v0.14.0", &debug.Module{Path: "../svmm-proto", Version: ""}), "devel"},
		"not a dependency":  {&debug.BuildInfo{Main: debug.Module{Path: "example.com/app"}}, "devel"},
		"the main module":   {&debug.BuildInfo{Main: debug.Module{Path: modulePath, Version: "(devel)"}}, "devel"},
	}
	for name, c := range cases {
		if got := protoVersionOf(c.bi); got != c.want {
			t.Errorf("%s: got %q, want %q", name, got, c.want)
		}
	}
	if ProtoVersion() == "" {
		t.Error("ProtoVersion is empty")
	}
}
