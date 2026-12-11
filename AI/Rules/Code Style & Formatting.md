# Code Style & Formatting
## Markdown Newlines
- When writing Markdown or .md files, please write the context after headers immediately after with 1 newline only, not with an extra 2nd newline (empty line) in between. For example, a header 1 and paragraph would be preferable to be written as this:

```md
# Header 1 Example
This paragraph text comes immediately after, with no empty line in between.

## A Second Header
However, in **between** sections, an empty line is preferred, such as between the "Header 1 Example" section and this "A Second Header" section.
```

## C# Code Float Literals ("f" Character)
- When writing C# code, please do not write the "f" for float literal values unless necessary (like for the value `0.2f`). For integer values like 3 or -19, omit the "f". When floating point math operations are required, please use one `(float)` cast instead if needed. For example, `float result = (float) 1 / someIntValue;`

## Casing
In general, I typically follow each language's naming conventions, with a few exceptions.
- For all languages, when an API member or name definition contains an acronym, I prefer it to be all lowercase, OR all uppercase, to match the casing that the acronym's first letter would be. For example, `jsonValue` or `someJSONValue` are preferred names.
    - If multiple acronyms appear consecutively, such as XMP, XML, and GM, I prefer an underscore (despite my typical preference to not use them) to separate the acronyms, and one after the last one. For example, `getXMP_XML_GM_Data`, `xmp_XML_GM_Data`, `XMP_XML_GM_Data`, or `XMP_XML_GM_DATA`, depending on the other casing rules. This helps my eyes immediately pick up on acronyms when reading API member names, like `ID`, `JSON`, `XML`, `HTTP`, or etc., if they are not the first characters of the name.
- In C#, I still name C# events as fields with `camelCase`. Otherwise, I follow all typical naming conventions.
    - I typically write `static readonly` and `const` fields in `PascalCase`, but would be okay if `SCREAMING_SNAKE_CASE` is used to be consistent with nearby existing code.
- In Python and Bash, I typically prefer to use `camelCase`, or `SCREAMING_SNAKE_CASE` for constants (including enum values), since I like to avoid underscores where possible.
    - However, in Python or Bash, you may choose between using `snake_case` and `camelCase` depending on which is more common so far in the current script for newly-defined API members. (So, if more of the API defined in the current file is `snake_case`, please use that to be consistent with the code, but otherwise, prefer `camelCase`).
    - Still prefer `PascalCase` for defining the type names of classes, enums, etc.
- In shader languages, I prefer to also avoid underscores for uniforms and variable names where possible. However, I do still use them for variables defined in the `_Properties { ... }` block (and their corresponding variables in the BEGINHLSL / HLSLINCLUDE / ENDHLSL blocks).
    - In Unity ComputeShaders, and native shaders (DX11, OpenGL, etc.), I prefer no underscores in variable names.

## Lifetime Methods & API Member Grouping
My preferences outlined in this section apply to lifetime methods like Constructors, Destructors, Dispose, Unity Messages (Awake, Start, Update, etc.) across any language.
When defining class, struct (or similar) types, I like to have my static fields, constants, and then instance fields at the top (typical convention) in that order.
After that, I like any properties (C#, Python getter/setters, for example).
After that, I like to begin lifetime methods starting with the constructor and/or destructor and/or dispose.
After that, I like validate/serialization callback methods (such as ISerializationCallbackReceiver, where used).

After that, I like to keep my Unity messages always together, and typically follow an order like this, based on their chronological, then logical ordering and grouping. Of course, we don't always include every Unity message, only the necessary, but this list should give you a good idea of ordering when they ARE included:
1. OnDrawGizmos / OnDrawGizmosSelected
2. OnValidate
3. Awake
4. OnEnable
5. OnDisable
6. Start
7. OnDestroy
8. FixedUpdate
9. Update
10. LateUpdate
11. Any other per-frame Unity messages here.
12. OnTriggerXXX callbacks
13. OnCollisionXXX callbacks
14. Any other Unity messages here.

After that, I like to have callback listeners for any events that I need a (private) method subscriber for, which I typically listen for (+=) and unlisten for (-=) during OnEnable/OnDisable, respectively.

After that, I have all the rest of my methods.

### Statics
I like to keep static API members together, and overloads of the same method name together (simplest signatures first, ascending order in complexity).
I tend to either put static API members at the very top or bottom of the script, but typically keep static fields/properties at the top of the script regardless (so if static API members are included and written at the bottom of the script, they would be just methods, while the top would still have the static fields/properties).

## Code Comments
Avoid writing comments when the line of code below it is already obvious in its intent. Only use code comments to point out when we had to unexpectedly perform something as a workaround, or there's a common "gotcha" regarding a method call or variable for example, or it is clear that the user didn't already know something.

For example, the `//NOTE:` comment below calls out an edge case, and is written as complete sentences to be as clear as possible for the reader. It refers to `gameObject` and `unityObjects` as nouns, because they are defined variables.

```cs
public class ModelLoadResult : IModelLoadResult, IDisposable {
    internal int modelLoadID;
    internal byte[] bytes;
    internal GameObject gameObject;

    internal JSONGltfImport importer;
    internal List<Object> unityObjects;

    private MeshCacheSet meshCache;
    private Task<Bounds> boundsTask;
    private Task<List<int>[]> duplicateVerticesTask;

    //NOTE: Because we may combine meshes later on, we expect that gameObject might be destroyed (and thus, don't check it here in these conditions).
    //  That is OK, we are still valid, because we need to allow disposal later on to be 100% sure we clean up everything (including our unityObjects internal list).
    public bool IsValid => modelLoadID > 0 && bytes != null;
}
```

In this other example, a `//NOTE:` comment is used to tangentially call out some required setup for the code to behave as intended. 

```cs
public Task<byte[]> RenderToPNG(Camera camera, bool maskMode) {
    int width = 1920;
    int height = 1080;

    CameraClearFlags prevFlags = camera.clearFlags;
    Color prevColor = camera.backgroundColor;
    bool prevMSAA = camera.allowMSAA;
    bool prevHDR = camera.allowHDR;
    AntialiasingMode? prevAA = null;
    bool? prevPP = null;
    if (camera.TryGetComponent(out UniversalAdditionalCameraData uacd)) {
        prevAA = uacd.antialiasing;
        prevPP = uacd.renderPostProcessing;
    }

    if (maskMode)
        SetCameraForMasking(camera);

    //NOTE: This code is written for..
    //  - ProjectSettings.colorSpace = ColorSpace.Linear
    //  - Use sRGB textures and uniform color, so they all are already sRGB for .png file writing (no conversion needed)
    RenderTexture rt = new(width, height, 24, GraphicsFormat.R8G8B8A8_SRGB);
    camera.targetTexture = rt;
    camera.Render();
}
```

## Code Spacing
When multiple lines of code are operating as a unit together to achieve a chunk of work, it is helpful to keep those lines of code together without newlines in between them. When the code begins a separate or new train of thought, an empty line in between helps to separate what is going on, without too many empty lines taking up screen space. For abstracted code that is just calling high-level methods, that is easier for a human to understand without extra space, so it's helpful to keep those calls close-together. In the depths of a complex algorithm spanning dozens to hundreds of lines of code, some occasional empty lines may help to separate parts of the algorithm.

## Code Indentation
Indentation is preferred as 4 space characters per-indent, regardless of language. However, in existing files, matching what is currently used takes first priority above that.

## Commit Messages
When writing commit messages that contain verbs, please use past tense to portray that fact that work **was** performed or completed. For example, a message like "Updated to Unity 6000.6.11" is good. However, if it's just a summary without a verb, that is okay too, such as a commit message saying "Copilot feedback".
