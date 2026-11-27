![](https://github.com/rubit0/NextGenSprites/blob/master/src/Assets/NextGenSprites/Utils/Editor/Icons/top_banner.png)

[Homepage](https://rubit0.github.io/NextGenSprites/) | [Wiki](https://github.com/rubit0/NextGenSprites/wiki) | [WebGL Demo](https://rubit0.github.io/NextGenSpritesDemo/) | [Video-Tutorials](https://youtu.be/bImZ1AxPobM)

# NextGenSprites 2

**NGS 2** is the new release of NextGenSprites, built for Unity 6 and the Universal Render Pipeline (URP). It brings normal-mapped lighting, reflections, sprite layering, dissolve, and Glass and Liquid refraction to Unity sprites.

## Getting started

Open the `src` folder in Unity **6000.3.28f1**. The project uses URP **17.3.0** with the Universal Renderer in Forward mode. The effects and DualMaterial demo scenes are under `Assets/NextGenSprites/Demo Scene`.

For Glass and Liquid in another Forward renderer, add the **Sprite Refraction Feature** and enable Render Graph. A shared capture includes opaque objects and ordinary transparent draws. If one refractor needs to sample another, set **Second Capture Queue** and place the foreground refractor in that queue or higher.

Add **Skip Sprite Refraction** to cameras that never draw Glass or Liquid to skip the color copy. The DualMaterial demo camera uses this opt-out. Disable the component if that camera needs to draw refractors.
