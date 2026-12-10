# SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
# SPDX-License-Identifier: AGPL-3.0-or-later
# Mesh a STEP file with OpenCASCADE (pip install cadquery-ocp).
# python step_mesh.py in.step out.stl out.json : one binary STL, attribute = solid index; json = per-solid bbox + name
import sys, json, struct
from OCP.STEPCAFControl import STEPCAFControl_Reader
from OCP.TDocStd import TDocStd_Document
from OCP.XCAFDoc import XCAFDoc_DocumentTool
from OCP.TDF import TDF_LabelSequence
from OCP.TDataStd import TDataStd_Name
from OCP.TCollection import TCollection_ExtendedString
from OCP.TopExp import TopExp_Explorer
from OCP.TopAbs import TopAbs_SOLID, TopAbs_FACE
from OCP.BRepMesh import BRepMesh_IncrementalMesh
from OCP.BRep import BRep_Tool
from OCP.TopLoc import TopLoc_Location
from OCP.TopoDS import TopoDS
from OCP.Bnd import Bnd_Box
from OCP.BRepBndLib import BRepBndLib
inp, outstl, outjson = sys.argv[1:4]
doc = TDocStd_Document(TCollection_ExtendedString("doc"))
r = STEPCAFControl_Reader(); r.SetNameMode(True); r.SetColorMode(True)
assert r.ReadFile(inp) == 1
r.Transfer(doc)
st = XCAFDoc_DocumentTool.ShapeTool_s(doc.Main())
labels = TDF_LabelSequence(); st.GetFreeShapes(labels)
shape = st.GetShape_s(labels.Value(1)) if labels.Length() == 1 else None
if shape is None:
    from OCP.TopoDS import TopoDS_Compound
    from OCP.BRep import BRep_Builder
    c = TopoDS_Compound(); b = BRep_Builder(); b.MakeCompound(c)
    for i in range(1, labels.Length()+1): b.Add(c, st.GetShape_s(labels.Value(i)))
    shape = c
BRepMesh_IncrementalMesh(shape, 0.03, False, 0.3, True)
tris = []; info = []
ex = TopExp_Explorer(shape, TopAbs_SOLID); si = 0
while ex.More():
    sol = ex.Current(); bb = Bnd_Box(); BRepBndLib.Add_s(sol, bb)
    x0,y0,z0,x1,y1,z1 = bb.Get(); n0 = len(tris)
    fx = TopExp_Explorer(sol, TopAbs_FACE)
    while fx.More():
        f = TopoDS.Face_s(fx.Current()); loc = TopLoc_Location()
        tri = BRep_Tool.Triangulation_s(f, loc)
        if tri is not None:
            trsf = loc.Transformation()
            pts = [tri.Node(i).Transformed(trsf) for i in range(1, tri.NbNodes()+1)]
            rev = f.Orientation() == 1
            for i in range(1, tri.NbTriangles()+1):
                a,b,c = tri.Triangle(i).Get()
                if rev: b,c = c,b
                tris.append((si, pts[a-1], pts[b-1], pts[c-1]))
        fx.Next()
    info.append({"i": si, "bb": [[round(x0,3),round(y0,3),round(z0,3)],[round(x1,3),round(y1,3),round(z1,3)]], "ntri": len(tris)-n0})
    si += 1; ex.Next()
with open(outstl, "wb") as f:
    f.write(b"\0"*80); f.write(struct.pack("<I", len(tris)))
    for s,a,b,c in tris:
        f.write(struct.pack("<12fH", 0,0,0, a.X(),a.Y(),a.Z(), b.X(),b.Y(),b.Z(), c.X(),c.Y(),c.Z(), s))
json.dump(info, open(outjson, "w"))
print("solids", si, "tris", len(tris))
