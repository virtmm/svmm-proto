package events

import (
	"runtime/debug"
	"strings"
)

// modulePath is the import path of this module.
const modulePath = "github.com/virtmm/svmm-proto"

// ProtoVersion is the svmm-proto release the running program was built with, for example
// "0.14.0" (no "v"), as `Registration.proto_version` carries it. It is read from the build
// information of the program, so it cannot be forgotten at a release. It is "devel" when the
// module has no release version (a test of this module, a replace to a local folder).
func ProtoVersion() string {
	bi, ok := debug.ReadBuildInfo()
	if !ok {
		return "devel"
	}
	return protoVersionOf(bi)
}

func protoVersionOf(bi *debug.BuildInfo) string {
	mod := &bi.Main
	if mod.Path != modulePath {
		mod = nil
		for _, d := range bi.Deps {
			if d.Path == modulePath {
				mod = d
				break
			}
		}
	}
	if mod == nil {
		return "devel"
	}
	if mod.Replace != nil {
		mod = mod.Replace
	}
	v := strings.TrimPrefix(mod.Version, "v")
	if v == "" || v == "(devel)" || strings.Contains(v, "-0.") || strings.HasSuffix(v, "+dirty") {
		return "devel"
	}
	return v
}
