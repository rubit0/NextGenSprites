![](https://github.com/rubit0/NextGenSprites/blob/master/Assets/NextGenSprites/Utils/Editor/Icons/top_banner.png)

[Homepage](https://rubit0.github.io/NextGenSprites/) | [Wiki](https://github.com/rubit0/NextGenSprites/wiki) | [WebGL Demo](https://rubit0.github.io/NextGenSpritesDemo/) | [Video-Tutorials](https://youtu.be/bImZ1AxPobM)

# NextGenSprites 2

**NGS 2** is the new release of NextGenSprites, built for Unity 6 and the Universal Render Pipeline (URP). It brings normal-mapped lighting, reflections, sprite layering, dissolve, and Glass and Liquid refraction to Unity sprites.

## Getting started

Install the package in Unity 6000.3 using **Window > Package Manager > Add package from git URL** with:

```
https://github.com/rubit0/NextGenSprites.git?path=/Assets/NextGenSprites
```

The package requires URP 17.3.0 and the Universal Renderer in Forward mode. In Package Manager, select **NextGenSprites 2** and import **Demo Scenes** from the Samples section. The imported sample contains the effects and DualMaterial scenes.

For Glass and Liquid in another Forward renderer, add the **Sprite Refraction Feature** and enable Render Graph. A shared capture includes opaque objects and ordinary transparent draws. If one refractor needs to sample another, set **Second Capture Queue** and place the foreground refractor in that queue or higher.

Add **Skip Sprite Refraction** to cameras that never draw Glass or Liquid to skip the color copy. The DualMaterial demo camera uses this opt-out. Disable the component if that camera needs to draw refractors.
